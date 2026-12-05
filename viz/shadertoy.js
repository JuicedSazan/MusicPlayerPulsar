/**
 * Pulsar v1.3 — Shadertoy-compatible adapter (WebGL2).
 *
 * Renders classic Shadertoy `mainImage(out vec4, in vec2)` shaders into the
 * player canvas and feeds them the music:
 *   iTime, iTimeDelta, iFrame, iResolution, iMouse
 *   iChannel0 — 1×256 spectrum texture (log-ish bins of the analyser)
 *   iChannel1 — 1×256 waveform texture
 *   iAudio    — vec4(bass, mid, treble, level)
 * Shaders compiled for WebGL1 still work: `texture2D` is aliased to `texture`
 * and the output goes to `gl_FragColor` via GLSL 300 ES compatibility defines.
 */
(function () {
  const HEADER = `#version 300 es
precision highp float;
uniform vec3 iResolution;
uniform float iTime;
uniform float iTimeDelta;
uniform float iFrame;
uniform vec4 iMouse;
uniform sampler2D iChannel0;
uniform sampler2D iChannel1;
uniform vec4 iAudio;
out vec4 outColor;
#define texture2D texture
#define gl_FragColor outColor
void mainImage(out vec4 fragColor, in vec2 fragCoord);
void main(){ vec4 c = vec4(0.0); mainImage(c, gl_FragCoord.xy); outColor = c; }`;
  const VERT = `#version 300 es
in vec2 aPos;
void main(){ gl_Position = vec4(aPos, 0.0, 1.0); }`;

  let gl = null, program = null, quad = null, currentId = '', startTime = 0, frame = 0, lastTime = 0;
  let texSpectrum = null, texWave = null, size = { width: 1, height: 1 };
  let failed = '';

  function compile(type, source) {
    const shader = gl.createShader(type);
    gl.shaderSource(shader, source);
    gl.compileShader(shader);
    if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
      const log = gl.getShaderInfoLog(shader);
      gl.deleteShader(shader);
      throw new Error(log || 'shader compile failed');
    }
    return shader;
  }

  function buildProgram(fragmentSource) {
    const prog = gl.createProgram();
    gl.attachShader(prog, compile(gl.VERTEX_SHADER, VERT));
    gl.attachShader(prog, compile(gl.FRAGMENT_SHADER, HEADER + '\n' + fragmentSource));
    gl.linkProgram(prog);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) {
      throw new Error(gl.getProgramInfoLog(prog) || 'program link failed');
    }
    return prog;
  }

  function makeTexture() {
    const tex = gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, tex);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.R8, 1, 256, 0, gl.RED, gl.UNSIGNED_BYTE, new Uint8Array(256));
    return tex;
  }

  function ensureGl(canvas) {
    if (gl && gl.canvas === canvas) return true;
    const ctx = canvas.getContext('webgl2', { alpha: false, antialias: false, depth: false });
    if (!ctx) return false;
    gl = ctx;
    quad = gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER, quad);
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    texSpectrum = makeTexture();
    texWave = makeTexture();
    program = null;
    currentId = '';
    return true;
  }

  async function loadShader(mode) {
    const id = String(mode).replace(/^st-/, '');
    if (currentId === id && program) return;
    const response = await fetch('/viz/shaders/' + id + '.glsl', { cache: 'force-cache' });
    if (!response.ok) throw new Error('шейдер ' + id + ' не загрузился (' + response.status + ')');
    const source = await response.text();
    program = buildProgram(source);
    currentId = id;
    startTime = performance.now();
    frame = 0;
    lastTime = 0;
    failed = '';
  }

  function upload(tex, data, gain, asSpectrum) {
    // 1 px wide rows are padded to 4 bytes unless the alignment is reset: without this
    // the spectrum texture is read misaligned and scenes that sample it look dead.
    gl.pixelStorei(gl.UNPACK_ALIGNMENT, 1);
    const bytes = new Uint8Array(256);
    const length = data && data.length ? data.length : 0;
    for (let i = 0; i < 256; i++) {
      const at = length ? Math.min(length - 1, Math.floor(i * length / 256)) : 0;
      const raw = length ? (data[at] || 0) : (asSpectrum ? 0 : 128);
      bytes[i] = asSpectrum
        ? Math.min(255, Math.pow(raw / 255, 0.8) * 255 * (gain || 1))
        : Math.max(0, Math.min(255, raw));
    }
    gl.bindTexture(gl.TEXTURE_2D, tex);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.R8, 1, 256, 0, gl.RED, gl.UNSIGNED_BYTE, bytes);
  }

  function resize(canvas, width, height) {
    const dpr = Math.min(window.devicePixelRatio || 1, 1.6);
    const w = Math.max(1, Math.round(width * dpr));
    const h = Math.max(1, Math.round(height * dpr));
    if (canvas.width !== w || canvas.height !== h) { canvas.width = w; canvas.height = h; }
    size = { width: w, height: h };
  }

  function drawError(canvas, message) {
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.fillStyle = '#10131f';
    ctx.fillRect(0, 0, canvas.width, canvas.height);
    ctx.fillStyle = '#ffb3b3';
    ctx.font = `${Math.round(canvas.height / 22)}px system-ui, sans-serif`;
    ctx.fillText(String(message).slice(0, 70), 24, 48);
  }

  async function render({ canvas, width, height, data, waveData, active, gain }) {
    if (!canvas) return;
    if (!ensureGl(canvas)) { drawError(canvas, 'WebGL2 недоступен'); return; }
    try {
      await loadShader(window.__pulsarShaderMode || 'st-plasma');
    } catch (error) {
      if (!failed) { failed = String(error.message || error); }
      drawError(canvas, 'Шейдер: ' + failed);
      return;
    }
    resize(canvas, width, height);
    gl.viewport(0, 0, size.width, size.height);
    gl.useProgram(program);
    gl.bindBuffer(gl.ARRAY_BUFFER, quad);
    const loc = gl.getAttribLocation(program, 'aPos');
    gl.enableVertexAttribArray(loc);
    gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);

    const now = performance.now();
    const dt = lastTime ? (now - lastTime) / 1000 : 1 / 60;
    lastTime = now;
    const time = (now - startTime) / 1000;
    frame += 1;

    const spectrum = data || new Uint8Array(256);
    upload(texSpectrum, spectrum, gain, true);
    upload(texWave, waveData, 1, false);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, texSpectrum);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, texWave);

    const uniform = (name, apply) => { const where = gl.getUniformLocation(program, name); if (where) apply(where); };
    uniform('iResolution', (l) => gl.uniform3f(l, size.width, size.height, 1));
    uniform('iTime', (l) => gl.uniform1f(l, time));
    uniform('iTimeDelta', (l) => gl.uniform1f(l, dt));
    uniform('iFrame', (l) => gl.uniform1f(l, frame));
    uniform('iMouse', (l) => gl.uniform4f(l, 0, 0, 0, 0));
    uniform('iChannel0', (l) => gl.uniform1i(l, 0));
    uniform('iChannel1', (l) => gl.uniform1i(l, 1));

    let bass = 0, mid = 0, treble = 0, total = 0;
    if (active && spectrum.length) {
      const third = Math.max(1, Math.floor(spectrum.length / 3));
      for (let i = 0; i < spectrum.length; i++) {
        const v = spectrum[i] / 255;
        total += v;
        if (i < third) bass += v; else if (i < third * 2) mid += v; else treble += v;
      }
      bass /= third; mid /= third; treble /= (spectrum.length - third * 2) || 1; total /= spectrum.length;
    }
    uniform('iAudio', (l) => gl.uniform4f(l, Math.min(1, bass * 1.4), Math.min(1, mid * 1.6), Math.min(1, treble * 2.0), Math.min(1, total * 1.8)));

    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }

  window.PulsarShadertoy = { render, getState: () => ({ id: currentId, failed }) };
})();