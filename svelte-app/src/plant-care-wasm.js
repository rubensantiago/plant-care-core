export async function loadPlantCareWasm(url, onOutput = () => {}) {
  if (location.protocol === 'file:') {
    throw new Error('Open this demo through the local web server. Run run-wasm-demo.command to start it.');
  }

  const decoder = new TextDecoder();
  const programName = new TextEncoder().encode('PlantCareCoreWasm.wasm\0');
  const success = 0;
  const badFileDescriptor = 8;
  const notImplemented = 52;
  const exited = Symbol('WASI program exited');
  let memory;
  const view = () => new DataView(memory.buffer);
  const bytes = (pointer, length) => new Uint8Array(memory.buffer, pointer, length);

  // This demo uses stdout, a clock and randomness. It has no browser filesystem.
  const wasi = {
    args_sizes_get: (count, size) => {
      view().setUint32(count, 1, true);
      view().setUint32(size, programName.length, true);
      return success;
    },
    args_get: (argv, buffer) => {
      view().setUint32(argv, buffer, true);
      bytes(buffer, programName.length).set(programName);
      return success;
    },
    environ_sizes_get: (count, size) => {
      view().setUint32(count, 0, true);
      view().setUint32(size, 0, true);
      return success;
    },
    environ_get: () => success,
    clock_time_get: (clock, _precision, result) => {
      if (clock !== 0 && clock !== 1) return notImplemented;
      const milliseconds = clock === 0 ? Date.now() : performance.now();
      view().setBigUint64(result, BigInt(Math.floor(milliseconds * 1_000_000)), true);
      return success;
    },
    fd_fdstat_get: (fd, result) => {
      if (fd !== 1 && fd !== 2) return badFileDescriptor;
      bytes(result, 24).fill(0);
      view().setUint8(result, 2); // Character device.
      view().setBigUint64(result + 8, 1n << 6n, true); // FD_WRITE.
      return success;
    },
    fd_prestat_get: () => badFileDescriptor,
    fd_write: (fd, iovs, count, written) => {
      if (fd !== 1 && fd !== 2) return badFileDescriptor;
      const data = view();
      let total = 0;
      for (let index = 0; index < count; index++) {
        const offset = iovs + index * 8;
        const pointer = data.getUint32(offset, true);
        const length = data.getUint32(offset + 4, true);
        onOutput(decoder.decode(bytes(pointer, length), { stream: true }));
        total += length;
      }
      data.setUint32(written, total, true);
      return success;
    },
    random_get: (pointer, length) => {
      const buffer = bytes(pointer, length);
      for (let start = 0; start < length; start += 65_536) {
        crypto.getRandomValues(buffer.subarray(start, start + 65_536));
      }
      return success;
    },
    proc_exit: (code) => {
      if (code !== 0) throw new Error(`The demo exited with code ${code}.`);
      throw exited;
    }
  };

  const response = await fetch(url, { signal: AbortSignal.timeout(20_000) });
  if (!response.ok) throw new Error(`WebAssembly download failed (HTTP ${response.status}).`);
  const contentType = response.headers.get('Content-Type') ?? '';
  const module = contentType.startsWith('application/wasm')
    ? await WebAssembly.compileStreaming(response)
    : await WebAssembly.compile(await response.arrayBuffer());
  for (const { name } of WebAssembly.Module.imports(module)) {
    wasi[name] ??= () => notImplemented;
  }
  const instance = await WebAssembly.instantiate(module, { wasi_snapshot_preview1: wasi });
  memory = instance.exports.memory;
  try {
    instance.exports._start();
  } catch (error) {
    if (error !== exited) throw error;
  }
  onOutput(decoder.decode());
  return instance.exports;
}

export async function loadRecommendations(url) {
  const { memory, malloc, free, recommendationJSON } = await loadPlantCareWasm(url);
  if ([malloc, free, recommendationJSON].some(fn => typeof fn !== 'function')) {
    throw new Error('The WebAssembly file needs to be rebuilt. Run build-wasm.sh and reload this page.');
  }

  const encoder = new TextEncoder();
  const decoder = new TextDecoder();
  return (species, moisture) => {
    const input = encoder.encode(species + '\0');
    const inputPointer = malloc(input.length);
    if (!inputPointer) throw new Error('The demo ran out of memory.');
    let resultPointer;
    try {
      new Uint8Array(memory.buffer, inputPointer, input.length).set(input);
      resultPointer = recommendationJSON(inputPointer, moisture);
      if (!resultPointer) throw new Error(`No recommendation is available for ${species}.`);
      const bytes = new Uint8Array(memory.buffer);
      const end = bytes.indexOf(0, resultPointer);
      if (end === -1) throw new Error('The recommendation returned invalid data.');
      return JSON.parse(decoder.decode(bytes.subarray(resultPointer, end)));
    } finally {
      if (resultPointer) free(resultPointer);
      free(inputPointer);
    }
  };
}
