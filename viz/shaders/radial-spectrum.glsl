// Spectrum sampled from iChannel0 (our analyser) drawn as a ring.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float ang = atan(p.y, p.x) / 6.28318 + 0.5;
  float spec = texture2D(iChannel0, vec2(ang, 0.5)).r;
  float inner = 0.18;
  float outer = inner + 0.05 + spec * (0.35 + iAudio.x * 0.4);
  float r = length(p);
  float bar = step(inner, r) * step(r, outer);
  vec3 col = mix(vec3(0.02), vec3(0.2, 1.0, 0.85), smoothstep(inner, outer, r));
  col += vec3(1.0, 0.5, 0.9) * spec * 0.6;
  col *= bar;
  fragColor = vec4(col + vec3(0.02, 0.02, 0.05), 1.0);
}
