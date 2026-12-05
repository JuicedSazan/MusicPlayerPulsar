// Aurora — curtain height per band, no texture sampling.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float x = uv.x;
  float band = mix(iAudio.x, iAudio.z, x);
  float h = 0.35 + band * 0.45 + sin(x * 9.0 + iTime * 0.7) * 0.06
          + sin(x * 17.0 - iTime * 1.3) * 0.03 * (0.5 + iAudio.y);
  float curtain = smoothstep(h + 0.02, h, uv.y) * smoothstep(0.0, 0.28, uv.y);
  float glow = smoothstep(h + 0.18, h, uv.y) * 0.4;
  vec3 col = vec3(0.0, 0.05, 0.10);
  col += vec3(0.2, 1.0, 0.6) * curtain * (0.5 + iAudio.x);
  col += vec3(0.4, 0.3, 1.0) * glow;
  col += vec3(0.9) * pow(max(0.0, 1.0 - abs(uv.y - h) * 26.0), 2.0) * (0.5 + iAudio.w);
  fragColor = vec4(col, 1.0);
}