// Kaleidoscope mandala: symmetry and rotation driven by audio.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float a = atan(p.y, p.x);
  float r = length(p);
  float sectors = 6.0 + floor(iAudio.z * 8.0);
  a = mod(a, 6.28318 / sectors);
  vec2 q = vec2(cos(a), sin(a)) * r;
  float t = iTime * 0.4 + iAudio.x;
  float rings = sin(r * 28.0 - t * 3.0) * 0.5 + 0.5;
  float petals = sin(atan(q.y, q.x) * sectors + t * 2.0) * 0.5 + 0.5;
  vec3 col = mix(vec3(0.05, 0.02, 0.15), vec3(1.0, 0.75, 0.2), rings * petals);
  col *= smoothstep(0.9, 0.1, r) * (0.4 + iAudio.w);
  fragColor = vec4(col, 1.0);
}
