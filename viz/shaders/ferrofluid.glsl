// Liquid metal — radius and shimmer driven by bass and level.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float t = iTime * 0.8;
  float r = length(p);
  float wobble = 0.03 * sin(p.x * 9.0 + t) + 0.03 * sin(p.y * 11.0 - t * 1.4)
               + iAudio.x * 0.10 * sin(atan(p.y, p.x) * 5.0 + t * 3.0);
  float body = 1.0 - smoothstep(0.30 + wobble - 0.01, 0.30 + wobble + 0.01, r);
  vec3 metal = 0.5 + 0.5 * cos(vec3(0.0, 1.7, 3.4) + r * 12.0 + iAudio.w * 4.0);
  vec3 col = mix(vec3(0.04, 0.05, 0.09), metal, body);
  col += vec3(1.0, 0.8, 0.35) * pow(max(0.0, 1.0 - length(p - vec2(0.16, 0.14)) * 4.0), 3.0) * body;
  col *= 0.7 + 0.6 * iAudio.w;
  fragColor = vec4(col, 1.0);
}