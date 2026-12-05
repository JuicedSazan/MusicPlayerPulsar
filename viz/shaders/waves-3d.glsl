// Sound waves — five stacked waves whose height follows iAudio bands.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float acc = 0.0;
  for (int i = 0; i < 5; i++){
    float fi = float(i);
    float band = mix(iAudio.x, iAudio.z, fi / 4.0);
    float amp = 0.04 + band * 0.24;
    float yy = 0.5 + sin(uv.x * (5.0 + fi * 2.0) + iTime * (1.2 + fi * 0.5) + fi) * amp;
    acc += smoothstep(0.010, 0.0, abs(uv.y - yy));
  }
  vec3 col = vec3(0.02, 0.03, 0.07) + acc * mix(vec3(0.2, 0.9, 1.0), vec3(1.0, 0.4, 0.9), uv.y);
  col *= 0.7 + 0.8 * iAudio.w;
  fragColor = vec4(col, 1.0);
}