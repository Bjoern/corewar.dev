// aMARS implementation of the persistent exMARS fighter API.
// Validation, diagnostic grouping and Fighter methods adapted from exMARS wasm/fighter-client.mjs.
const HILL_KEYS = ["coreSize", "cycles", "processes", "maxLength", "minDistance"];
const MAX_SOURCE_BYTES = 65536;
const MAX_ROUNDS = 1000000;
const MAX_WARRIORS = 36; // pMARS MAXWARRIOR
const MAX_FIXED_POSITION = 2 ** 30; // pMARS MAXCORESIZE, the largest -F
const encoder = new TextEncoder();
const decoder = new TextDecoder();
const fields = [
  "cycles_run",
  "alive",
  "end_procs",
  "max_procs",
  "splits",
  "unique_exec",
  "unique_reads",
  "unique_writes",
  "unique_incdec",
  "external_writes",
  "total_writes",
  "write_span",
  "read_span",
  "exec_span",
  "active_span",
];

// Share the compiled code within this worker. Each context gets its own
// instance and memory. A failed network request can be retried.
let defaultModule;
async function loadDefault() {
  const url = new URL("./amars.wasm", import.meta.url);
  url.search = new URL(import.meta.url).search;
  if (url.protocol === "file:") {
    const { readFile } = await import("node:fs/promises");
    return WebAssembly.compile(await readFile(url));
  }
  const response = await fetch(url);
  if (!response.ok) throw new Error("Cannot fetch amars.wasm: " + response.status);
  return WebAssembly.compile(await response.arrayBuffer());
}

async function instantiate(binary) {
  if (!binary) {
    defaultModule ??= loadDefault().catch((error) => {
      defaultModule = undefined;
      throw error;
    });
    binary = await defaultModule;
  }
  // libc may split lines across writes. Keep stdout and stderr independent.
  const lines = [];
  const streams = [null, [], []];
  const badFd = () => 8;
  const wasi = {
    fd_read: badFd,
    fd_write(fd, vectors, count, written) {
      if (fd !== 1 && fd !== 2) return 8;
      const view = new DataView(w.memory.buffer);
      let total = 0;
      for (let i = 0; i < count; i++, vectors += 8) {
        const start = view.getUint32(vectors, true);
        const length = view.getUint32(vectors + 4, true);
        const line = streams[fd];
        for (const byte of new Uint8Array(view.buffer, start, length)) {
          if (byte === 0 || byte === 10) {
            lines.push(diagnosticLine(line));
            line.length = 0;
          } else line.push(byte);
        }
        total += length;
      }
      view.setUint32(written, total, true);
      return 0;
    },
    fd_seek: badFd,
    fd_close: badFd,
    proc_exit(code) {
      throw new Error("aMARS exited with code " + code);
    },
    clock_time_get(_id, _precision, address) {
      new DataView(w.memory.buffer).setBigUint64(address, BigInt(Date.now()) * 1000000n, true);
      return 0;
    },
  };
  const module = binary instanceof WebAssembly.Module ? binary : await WebAssembly.compile(binary);
  const { exports: w } = await WebAssembly.instantiate(module, { wasi_snapshot_preview1: wasi });
  w._initialize();

  return { w, lines };
}

// exMARS's Emscripten console consumes the indicated number of UTF-8 bytes
// even when the parser quotes only the first byte of an invalid token.
function diagnosticLine(bytes) {
  let text = "";
  for (let i = 0; i < bytes.length;) {
    const first = bytes[i++];
    if (first < 128) {
      text += String.fromCharCode(first);
      continue;
    }
    const extra = first < 224 ? 1 : first < 240 ? 2 : 3;
    let code = first & (63 >> extra);
    for (let j = 0; j < extra; j++) code = (code << 6) | (bytes[i++] & 63);
    text += String.fromCodePoint(code > 0x10ffff ? 0xfffd : code);
  }
  return text;
}

function readString(w, ptr) {
  const heap = new Uint8Array(w.memory.buffer);
  return decoder.decode(heap.subarray(ptr, heap.indexOf(0, ptr)));
}
function createContext(w, h) {
  const ctx = w.amars_create(h.coreSize, h.cycles, h.processes, h.maxLength, h.minDistance);
  if (!ctx) throw Error("Invalid hill settings or insufficient memory");
  return ctx;
}
/** Returns a frozen copy of the five hill settings; throws on anything else. */
export function validateHill(hill) {
  if (!hill || typeof hill !== "object") throw new TypeError("hill must be an object");
  for (const key of Object.keys(hill)) {
    if (!HILL_KEYS.includes(key)) throw new Error(`Unsupported hill setting: ${key}`);
  }
  const h = {};
  for (const key of HILL_KEYS) {
    if (!Number.isSafeInteger(hill[key]) || hill[key] < 1) throw new RangeError(`Invalid ${key}`);
    h[key] = hill[key];
  }
  if (
    h.coreSize > 65535 || h.processes > 1000000 || h.cycles > 100000000 ||
    h.maxLength > h.minDistance || h.minDistance * 2 > h.coreSize
  ) {
    throw new RangeError("Invalid hill settings");
  }
  return Object.freeze(h);
}

/** Splits pMARS diagnostics into "Warning…"/"Error…" blocks and other lines. */
function splitDiagnostics(lines) {
  const warnings = [], errors = [], other = [];
  let current = null;
  for (const line of lines) {
    if (/^(Warning|Error)\b/.test(line)) {
      current = { list: line.startsWith("Error") ? errors : warnings, lines: [line] };
      current.list.push(current);
    } else if (current && /^\s/.test(line) && line.trim()) current.lines.push(line);
    else {
      current = null;
      if (line.trim() && !/^Number of warnings/.test(line)) other.push(line.trim());
    }
  }
  const text = (list) => list.map((b) => b.lines.join("\n"));
  return { warnings: text(warnings), errors: text(errors), other };
}

// Share one parser per realm. After the await, each call runs synchronously
// through copying all borrowed results. Never reuse a trapped instance.
let parser;
export async function assemble(source, hill, { rounds = 1, icws88 = false } = {}) {
  if (typeof source !== "string") throw new TypeError("source must be a string");
  const bytes = encoder.encode(source);
  if (bytes.length > MAX_SOURCE_BYTES) throw new RangeError("Warrior source exceeds 64 KiB");
  if (source.includes("\0")) throw new RangeError("Warrior source contains a NUL character");
  const h = validateHill(hill);
  if (!Number.isSafeInteger(rounds) || rounds < 1 || rounds > MAX_ROUNDS) {
    throw new RangeError("Invalid rounds");
  }
  if (typeof icws88 !== "boolean") throw new TypeError("icws88 must be boolean");

  const entry = parser ??= instantiate().catch((error) => {
    parser = undefined;
    throw error;
  });
  const state = await entry;
  if (entry !== parser) return assemble(source, h, { rounds, icws88 });
  const { w, lines } = state;
  if (!state.ctx || HILL_KEYS.some((key) => state.hill[key] !== h[key])) {
    if (state.ctx) w.amars_destroy(state.ctx);
    state.ctx = 0;
    state.ctx = createContext(w, h);
    state.hill = h;
  }
  const ctx = state.ctx;
  const ptr = w.malloc(bytes.length + 1);
  if (!ptr) throw Error("Out of memory");
  const input = new Uint8Array(w.memory.buffer, ptr, bytes.length + 1);
  input.set(bytes);
  input[bytes.length] = 0;
  let status;
  try {
    w.amars_set_icws88(ctx, Number(icws88));
    status = w.amars_assemble(ctx, ptr, rounds);
    w.free(ptr);
  } catch (error) {
    parser = undefined;
    if (!(error instanceof WebAssembly.RuntimeError)) throw error;
    return { ok: false, errors: "Assembler aborted: " + error.message, warnings: "" };
  }
  if (w.memory.buffer.byteLength > 32 * 1024 * 1024) parser = undefined;
  const d = splitDiagnostics(lines);
  lines.length = 0;
  // EX_E_ARG (-2) reports an ordinary parser rejection.
  if (status < 0 && status !== -2) throw Error(readString(w, w.amars_error(ctx)));
  if (status !== 0) {
    const message = readString(w, w.amars_error(ctx));
    const errors = d.errors.length
      ? [...d.errors, ...d.other]
      : [`Error:\n        ${message}`, ...d.other];
    return { ok: false, errors: errors.join("\n"), warnings: d.warnings.join("\n") };
  }
  const base = w.amars_result(ctx) >> 2;
  const heap = new Int32Array(w.memory.buffer);
  const count = heap[base], instructions = [];
  for (let i = 0; i < count; i++) {
    instructions.push(Array.from(heap.subarray(base + 6 + 6 * i, base + 12 + 6 * i)));
  }
  return {
    ok: true,
    instructions,
    start: heap[base + 1],
    pin: heap[base + 2] ? heap[base + 3] : null,
    name: readString(w, w.amars_name(ctx)),
    author: readString(w, w.amars_author(ctx)),
    warnings: d.warnings,
  };
}

class Fighter {
  #m;
  #ctx = 0;
  #early = true;
  #hill;
  #out;
  #manyIn;
  #manyOut;
  #scratch = 0;
  #scratchInts = 0;
  #handles = new Set();
  #i32;
  #u32;

  constructor(module) {
    this.#m = module;
    this.#out = module.malloc(4 * fields.length);
    this.#manyIn = module.malloc(4 * MAX_WARRIORS);
    this.#manyOut = module.malloc(4 * MAX_WARRIORS * (MAX_WARRIORS + 1));
    if (!this.#out || !this.#manyIn || !this.#manyOut) throw new Error("Out of memory");
  }

  #i32View() {
    const buf = this.#m.memory.buffer;
    if (!this.#i32 || this.#i32.buffer !== buf) {
      this.#i32 = new Int32Array(buf);
      this.#u32 = new Uint32Array(buf);
    }
    return this.#i32;
  }

  #u32View() {
    const buf = this.#m.memory.buffer;
    if (!this.#u32 || this.#u32.buffer !== buf) {
      this.#i32 = new Int32Array(buf);
      this.#u32 = new Uint32Array(buf);
    }
    return this.#u32;
  }

  #live() {
    if (!this.#m) throw new Error("Fighter disposed");
    return this.#m;
  }

  #check(status) {
    if (status < 0) {
      throw new Error(`exMARS fighter: ${readString(this.#m, this.#m.amars_error(this.#ctx))}`);
    }
    return status;
  }

  #handle(h) {
    if (!Number.isSafeInteger(h) || !this.#handles.has(h)) {
      throw new RangeError("Unknown warrior handle");
    }
    return h;
  }

  /** The current hill settings (frozen). */
  get hill() {
    return this.#hill;
  }

  /** Applies new hill settings; drops all loaded warriors. */
  configure(hill) {
    const m = this.#live(), h = validateHill(hill);
    this.#handles.clear();
    this.#hill = undefined;
    if (this.#ctx) m.amars_destroy(this.#ctx);
    this.#ctx = 0;
    this.#ctx = createContext(m, h);
    m.amars_set_early_exit(this.#ctx, Number(this.#early));
    this.#hill = h;
  }

  /** Safe early ties (default on), as the Python binding's early_exit. */
  setEarlyExit(on) {
    if (typeof on !== "boolean") throw new TypeError("earlyExit must be boolean");
    this.#live().amars_set_early_exit(this.#ctx, Number(on));
    this.#early = on;
  }

  /** Loads an assemble() result ({instructions, start, pin}); returns a handle. */
  load(warrior) {
    const m = this.#live();
    if (!this.#hill) throw new Error("Fighter not configured");
    if (!warrior || typeof warrior !== "object") throw new TypeError("warrior must be an object");
    if (warrior.ok === false) throw new Error("Cannot load a warrior that failed to assemble");
    const { instructions, start, pin = null } = warrior;
    if (
      !Array.isArray(instructions) || instructions.length < 1 ||
      instructions.length > this.#hill.maxLength
    ) {
      throw new RangeError("instructions must hold 1..maxLength entries");
    }
    if (!Number.isSafeInteger(start) || start < 0 || start >= instructions.length) {
      throw new RangeError("Invalid start");
    }
    if (pin !== null && (!Number.isSafeInteger(pin) || pin < -0x80000000 || pin > 0x7fffffff)) {
      throw new RangeError("Invalid pin");
    }
    const ints = instructions.length * 6;
    if (ints > this.#scratchInts) {
      if (this.#scratch) m.free(this.#scratch);
      this.#scratch = m.malloc(ints * 4);
      this.#scratchInts = this.#scratch ? ints : 0;
      if (!this.#scratch) throw new Error("Out of memory");
    }
    const heap = new Int32Array(m.memory.buffer), base = this.#scratch >> 2;
    instructions.forEach((t, i) => {
      if (
        !Array.isArray(t) || t.length !== 6 ||
        t.some((n) => !Number.isSafeInteger(n) || n < -0x80000000 || n > 0x7fffffff)
      ) {
        throw new RangeError(`Instruction ${i} must be 6 32-bit integers`);
      }
      heap.set(t, base + 6 * i);
    });
    const h = this.#check(
      m.amars_load(this.#ctx, this.#scratch, instructions.length, start, pin === null ? 0 : 1, pin ?? 0),
    );
    this.#handles.add(h);
    return h;
  }

  unload(handle) {
    const m = this.#live();
    this.#check(m.amars_unload(this.#ctx, this.#handle(handle)));
    this.#handles.delete(handle);
  }

  #result() {
    const b = this.#out >> 2, heap = this.#i32View();
    return { wins: heap[b], ties: heap[b + 1], losses: heap[b + 2] };
  }

  #checkPosition(position) {
    const { minDistance } = this.#hill;
    if (
      !Number.isSafeInteger(position) ||
      (position !== 0 && (position < minDistance || position > MAX_FIXED_POSITION))
    ) {
      throw new RangeError(`position must be 0 or ${minDistance}..${MAX_FIXED_POSITION}`);
    }
  }

  /**
   * One match of `rounds` rounds, P-space fresh for the match. `position` has the
   * meaning of the CLI's -F: a placement seed (0 = random), same results as pMARS.
   * Returns warrior a's {wins, ties, losses}.
   */
  fight(a, b, options = {}) {
    const { rounds, position = 0 } = options;
    const m = this.#live();
    for (const key in options) {
      if (Object.hasOwn(options, key) && key !== "rounds" && key !== "position") {
        throw new Error(`Unsupported fight option: ${key}`);
      }
    }
    this.#handle(a);
    this.#handle(b);
    if (!Number.isSafeInteger(rounds) || rounds < 1 || rounds > MAX_ROUNDS) {
      throw new RangeError("Invalid rounds");
    }
    this.#checkPosition(position);
    this.#check(m.amars_fight(this.#ctx, a, b, rounds, position, this.#out));
    return this.#result();
  }

  /**
   * One match of 2..36 warriors (handles may repeat), as pMARS runs a multi-warrior
   * battle: placements from `position` as the CLI's -F (0 = random), starting order
   * rotated each round, P-space fresh per match and shared by equal PINs.
   * Returns {results}: results[i][0] = rounds warrior i ended dead, results[i][k] =
   * rounds it ended alive with k survivors (k = 1..n), in input order.
   */
  fightMany(handles, options = {}) {
    const { rounds, position = 0 } = options;
    const m = this.#live();
    for (const key in options) {
      if (Object.hasOwn(options, key) && key !== "rounds" && key !== "position") {
        throw new Error(`Unsupported fight option: ${key}`);
      }
    }
    if (!Array.isArray(handles) || handles.length < 2 || handles.length > MAX_WARRIORS) {
      throw new RangeError(`handles must list 2..${MAX_WARRIORS} warriors`);
    }
    handles.forEach((h) => this.#handle(h));
    const n = handles.length, { coreSize, minDistance } = this.#hill;
    if (n * minDistance > coreSize) throw new RangeError("warriors * minDistance exceeds coreSize");
    if (!Number.isSafeInteger(rounds) || rounds < 1 || rounds > MAX_ROUNDS) {
      throw new RangeError("Invalid rounds");
    }
    this.#checkPosition(position);
    this.#i32View().set(handles, this.#manyIn >> 2);
    this.#check(m.amars_fight_many(this.#ctx, this.#manyIn, n, rounds, position, this.#manyOut));
    const base = this.#manyOut >> 2, heap = this.#i32View(), results = [];
    for (let i = 0; i < n; i++) {
      results.push(Array.from(heap.subarray(base + i * (n + 1), base + (i + 1) * (n + 1))));
    }
    return { results };
  }

  /**
   * pMARS -P: one match playing every legal relative position in both starting
   * orders once, P-space kept between its rounds. `position` seeds the order
   * as -F does (0 = random); the order matters only to warriors using P-space.
   */
  exact(a, b, options = {}) {
    const { position = 0 } = options;
    const m = this.#live();
    const { coreSize, minDistance } = this.#hill;
    for (const key in options) {
      if (Object.hasOwn(options, key) && key !== "position") {
        throw new TypeError("unknown option " + key);
      }
    }
    this.#checkPosition(position);
    this.#handle(a);
    this.#handle(b);
    this.#check(m.amars_fight_exact(this.#ctx, a, b, position, this.#out));
    return { ...this.#result(), rounds: 2 * (coreSize - 2 * minDistance + 1) };
  }

  soloTrace(handle, cycles) {
    const m = this.#live();
    this.#handle(handle);
    if (!Number.isSafeInteger(cycles) || cycles < 0 || cycles > 0x7fffffff) {
      throw new RangeError("Invalid cycles");
    }
    this.#check(m.amars_solo_trace(this.#ctx, handle, cycles, this.#out));
    const b = this.#out >> 2, v = this.#u32View();
    return {
      cycles_run: v[b],
      alive: v[b + 1],
      end_procs: v[b + 2],
      max_procs: v[b + 3],
      splits: v[b + 4],
      unique_exec: v[b + 5],
      unique_reads: v[b + 6],
      unique_writes: v[b + 7],
      unique_incdec: v[b + 8],
      external_writes: v[b + 9],
      total_writes: v[b + 10],
      write_span: v[b + 11],
      read_span: v[b + 12],
      exec_span: v[b + 13],
      active_span: v[b + 14],
    };
  }

  /** Releases the instance. The object can't be used afterwards. */
  dispose() {
    if (!this.#m) return;
    if (this.#ctx) this.#m.amars_destroy(this.#ctx);
    if (this.#scratch) this.#m.free(this.#scratch);
    this.#m.free(this.#out);
    this.#m.free(this.#manyIn);
    this.#m.free(this.#manyOut);
    this.#handles.clear();
    this.#m = null;
  }
}

export async function createFighter(hill, { binary } = {}) {
  const h = validateHill(hill);
  const { w } = await instantiate(binary);
  const fighter = new Fighter(w);
  fighter.configure(h);
  return fighter;
}
