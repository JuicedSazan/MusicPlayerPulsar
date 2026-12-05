/**
 * Pulsar v1.3 — projectM engine (MilkDrop running as WebAssembly).
 *
 * Vendored runtime: @koel-project/projectm-wasm 1.0.0 (projectM v4.1.8, LGPL-2.1).
 * The factory is exposed as the global `KoelProjectM` and returns a promise for the
 * module instance; C exports live on it as `_koel_projectm_*`.
 *
 * Loaded lazily: the ~1 MB wasm and the preset list are fetched only when a projectM
 * scene is chosen, so the page stays light.
 */
(function () {
  let module = null, loadingPromise = null, ready = false, canvas = null;
  let size = { width: 1, height: 1 }, currentPreset = '', failed = '';

  const INDEX_URL = './presets/projectm/index.json';
  let index = null;

  async function loadIndex() {
    if (index) return index;
    const response = await fetch(INDEX_URL, { cache: 'force-cache' });
    if (!response.ok) throw new Error('список projectM-пресетов не загрузился (' + response.status + ')');
    index = await response.json();
    return index;
  }

  function loadRuntime() {
    if (loadingPromise) return loadingPromise;
    loadingPromise = new Promise((resolve, reject) => {
      const script = document.createElement('script');
      script.src = '/vendor/projectm/koel_projectm.js';
      script.onload = () => {
        const factory = window.KoelProjectM;
        if (typeof factory !== 'function') {
          reject(new Error('projectM runtime без фабрики KoelProjectM'));
          return;
        }
        Promise.resolve(factory({ locateFile: (path) => '/vendor/projectm/' + path }))
          .then((instance) => { module = instance; resolve(module); })
          .catch(reject);
      };
      script.onerror = () => reject(new Error('не удалось загрузить /vendor/projectm/koel_projectm.js'));
      document.head.appendChild(script);
    });
    return loadingPromise;
  }

  function writeString(text) {
    const bytes = new TextEncoder().encode(text + '\0');
    const pointer = module._malloc(bytes.length);
    module.HEAPU8.set(bytes, pointer);
    return pointer;
  }

  async function ensureScene(target, width, height) {
    if (!module) await loadRuntime();
    const dpr = Math.min(window.devicePixelRatio || 1, 1.5);
    const pixelWidth = Math.max(1, Math.round(width * dpr));
    const pixelHeight = Math.max(1, Math.round(height * dpr));

    if (canvas !== target || !ready) {
      if (ready) { try { module._koel_projectm_destroy(); } catch (e) { /* ignore */ } }
      target.width = pixelWidth;
      target.height = pixelHeight;
      if (!target.id) throw new Error('у канваса нет id — projectM не может создать контекст');
      // The C signature wants a selector string: marshal it like the preset text.
      const selectorPointer = writeString('#' + target.id);
      const status = module._koel_projectm_init(selectorPointer, pixelWidth, pixelHeight);
      module._free(selectorPointer);
      if (status !== 0) throw new Error('projectM не инициализировался (код ' + status + ')');
      canvas = target;
      size = { width: pixelWidth, height: pixelHeight };
      ready = true;
      currentPreset = '';
      return;
    }
    if (pixelWidth !== size.width || pixelHeight !== size.height) {
      target.width = pixelWidth;
      target.height = pixelHeight;
      size = { width: pixelWidth, height: pixelHeight };
      module._koel_projectm_resize(pixelWidth, pixelHeight);
    }
  }

  async function loadPreset(presetId) {
    if (currentPreset === presetId) return;
    const data = await loadIndex();
    const entry = (data.presets || []).find((item) => item.id === presetId);
    if (!entry) throw new Error('неизвестный projectM-пресет: ' + presetId);
    const response = await fetch('./presets/projectm/' + entry.file, { cache: 'force-cache' });
    if (!response.ok) throw new Error('пресет ' + entry.name + ' не загрузился (' + response.status + ')');
    const text = await response.text();
    const pointer = writeString(text);
    module._koel_projectm_load_preset(pointer);
    module._free(pointer);
    currentPreset = presetId;
  }

  function pushAudio(analyser) {
    if (!ready || !analyser) return;
    const samples = new Float32Array(analyser.fftSize);
    analyser.getFloatTimeDomainData(samples);
    const pointer = module._malloc(samples.length * 4);
    module.HEAPF32.set(samples, pointer >> 2);
    module._koel_projectm_add_pcm(pointer, samples.length);
    module._free(pointer);
  }

  async function render({ mode, canvas: target, width, height, analyser }) {
    if (!target) return;
    try {
      await ensureScene(target, width, height);
      await loadPreset(mode);
      pushAudio(analyser);
      module._koel_projectm_render();
      failed = '';
    } catch (error) {
      const message = String(error && (error.message || error));
      if (failed !== message) { failed = message; console.warn('[projectM]', message); }
      const hint = document.getElementById('vizHint');
      if (hint) hint.textContent = 'projectM: ' + message;
    }
  }

  async function listPresets() {
    const data = await loadIndex();
    return (data.presets || []).map((item) => ({ id: item.id, name: item.name, desc: 'projectM · .milk' }));
  }

  function destroy() {
    if (ready) { try { module._koel_projectm_destroy(); } catch (e) { /* ignore */ } }
    ready = false;
    canvas = null;
    currentPreset = '';
  }

  window.PulsarProjectM = { render, listPresets, destroy, getState: () => ({ ready, preset: currentPreset, failed }) };
})();
