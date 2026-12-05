// Data mosh — horizontal glitches triggered by treble, colour by level.
float hash(float n){ return fract(sin(n) * 43758.5453); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float line = floor(uv.y * iResolution.y / 3.0);
  float frame = floor(iTime * (4.0 + iAudio.z * 20.0));
  float glitch = step(0.95 - iAudio.z * 0.45, hash(line + frame));
  uv.x += glitch * (hash(line) - 0.5) * (0.08 + iAudio.z * 0.25);
  vec3 base = mix(vec3(0.05, 0.0, 0.12), vec3(0.9, 0.2, 1.0), iAudio.y);
  vec3 col = base * (0.25 + uv.y * 0.6) + glitch * vec3(0.9, 0.8, 1.0) * 0.6;
  col *= 0.75 + 0.6 * sin(uv.y * iResolution.y * 3.14);
  col *= 0.5 + iAudio.w * 1.6;
  fragColor = vec4(col, 1.0);
}