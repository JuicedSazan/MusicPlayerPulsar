// Kaleidoscope — symmetry changes with treble, brightness with level.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float r = length(p);
  float a = atan(p.y, p.x);
  float sectors = 5.0 + floor(iAudio.z * 9.0);
  float seg = 6.28318 / sectors;
  a = mod(a, seg);
  if (a > seg * 0.5) a = seg - a;
  vec2 q = vec2(cos(a), sin(a)) * r;
  float t = iTime * (0.5 + iAudio.x);
  float rings = 0.5 + 0.5 * sin(r * 24.0 - t * 3.0);
  float petals = 0.5 + 0.5 * sin(q.x * 13.0 + t * 2.0 + r * 7.0);
  vec3 col = mix(vec3(0.07, 0.02, 0.20), vec3(1.0, 0.78, 0.25), rings * petals);
  col += vec3(0.35, 0.15, 0.85) * smoothstep(0.55, 0.0, r) * (0.3 + iAudio.w);
  col *= 0.6 + 0.8 * smoothstep(1.05, 0.1, r);
  fragColor = vec4(col, 1.0);
}