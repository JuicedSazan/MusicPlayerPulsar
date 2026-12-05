// Spectral rings — spectrum reconstructed from iAudio bands, no texture.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float r = length(p);
  float a = atan(p.y, p.x) / 6.28318 + 0.5;
  float sector = floor(a * 32.0) / 32.0;
  float energy = mix(iAudio.x, iAudio.z, sector);
  energy = mix(energy, iAudio.y, 0.35 + 0.3 * sin(iTime * 0.7 + sector * 6.28));
  float height = 0.10 + energy * (0.45 + iAudio.w * 0.5);
  float bar = step(0.16, r) * step(r, 0.16 + height);
  vec3 col = mix(vec3(0.02, 0.02, 0.05), vec3(0.25, 0.95, 0.85), smoothstep(0.16, 0.66, r));
  col += vec3(1.0, 0.45, 0.85) * energy * 0.8 * bar;
  fragColor = vec4(col, 1.0);
}