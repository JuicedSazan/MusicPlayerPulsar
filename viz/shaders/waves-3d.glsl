// Layered travelling waves reacting to mid frequencies.
float waveRand(float f){ return fract(sin(f * 12.9898) * 43758.5453); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  float y = uv.y;
  float acc = 0.0;
  for (int i = 0; i < 5; i++){
    float fi = float(i);
    float amp = 0.06 + texture2D(iChannel0, vec2(fi / 5.0 + uv.x * 0.2, 0.5)).r * 0.18;
    float yy = 0.5 + sin(uv.x * (6.0 + fi * 2.5) + iTime * (1.0 + fi * 0.4) + waveRand(fi)) * amp;
    acc += smoothstep(0.012, 0.0, abs(y - yy));
  }
  vec3 col = vec3(0.02, 0.03, 0.08) + acc * mix(vec3(0.2, 0.9, 1.0), vec3(1.0, 0.4, 0.9), uv.y);
  fragColor = vec4(col, 1.0);
}