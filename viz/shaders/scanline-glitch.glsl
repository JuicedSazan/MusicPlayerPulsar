// Scanlines and glitched offsets that jump on transients (treble).
float hash(float n){ return fract(sin(n) * 43758.5453); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float line = floor(uv.y * iResolution.y / 3.0);
  float glitch = step(0.92 - iAudio.z * 0.3, hash(line + floor(iTime * 8.0)));
  uv.x += glitch * (hash(line) - 0.5) * 0.15;
  float spec = texture2D(iChannel0, vec2(uv.x, 0.5)).r;
  vec3 col = vec3(0.05, 0.0, 0.12) + spec * vec3(0.9, 0.2, 1.0);
  col *= 0.7 + 0.5 * sin(uv.y * iResolution.y * 3.14);
  fragColor = vec4(col, 1.0);
}
