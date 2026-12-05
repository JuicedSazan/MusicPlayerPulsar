// Plasma with audio — reacts to bass (iAudio.x) and the spectrum texture.
float noise(vec2 p){ return sin(p.x)*sin(p.y); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.xy;
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float t = iTime * 0.5 + iAudio.x * 1.6;
  float v = 0.0;
  v += sin(p.x * 6.0 + t);
  v += sin(p.y * 5.0 - t * 1.3);
  v += sin((p.x + p.y) * 4.0 + t * 0.7);
  v += sin(length(p * (3.0 - iAudio.z * 1.5)) - t * 2.0);
  v *= 0.25;
  vec3 col = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + v * 6.28 + iAudio.w * 2.0);
  col *= 0.55 + 0.75 * iAudio.w;
  fragColor = vec4(col, 1.0);
}
