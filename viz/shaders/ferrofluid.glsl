// Liquid metallic blob: radius modulated by bass.
float ball(vec2 p, float r){ return 1.0 - smoothstep(r - 0.01, r + 0.01, length(p)); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float t = iTime * 0.6;
  float r = 0.28 + iAudio.x * 0.12;
  float wobble = sin(p.x * 9.0 + t) * 0.03 + sin(p.y * 11.0 - t * 1.4) * 0.03;
  float body = ball(p, r + wobble);
  vec3 col = vec3(0.06, 0.07, 0.12);
  vec3 metal = 0.5 + 0.5 * cos(vec3(0.0, 1.6, 3.2) + length(p) * 12.0 + iAudio.w * 3.0);
  col = mix(col, metal, body);
  col += vec3(0.9, 0.7, 0.3) * pow(max(0.0, 1.0 - length(p - vec2(0.18, 0.16)) * 4.0), 3.0) * body;
  fragColor = vec4(col, 1.0);
}
