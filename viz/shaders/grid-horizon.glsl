// Retro grid horizon pulsing with the beat.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  vec2 p = (uv - 0.5);
  float horizon = 0.5;
  vec3 col = vec3(0.02, 0.02, 0.06);
  if (uv.y > horizon) {
    float z = 0.35 / (uv.y - horizon + 0.02 + iAudio.x * 0.06);
    float lines = abs(fract(z - iTime * (0.4 + iAudio.x)) - 0.5);
    float vertical = abs(fract((uv.x - 0.5) * (6.0 + z)) - 0.5);
    float grid = smoothstep(0.03, 0.0, lines) + smoothstep(0.03, 0.0, vertical);
    col += vec3(0.0, 0.9, 0.8) * grid * (0.5 + iAudio.w);
  }
  col += vec3(1.0, 0.2, 0.6) * pow(max(0.0, 1.0 - abs(uv.y - horizon) * 20.0), 2.0) * (0.4 + iAudio.x);
  fragColor = vec4(col, 1.0);
}
