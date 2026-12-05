// Particle streamers — 3 layers, brightness and size follow iAudio bands.
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.y;
  vec3 col = vec3(0.01, 0.01, 0.03);
  for (int i = 0; i < 3; i++){
    float fi = float(i);
    vec2 g = uv * (9.0 + fi * 6.0) + vec2(0.0, iTime * (0.3 + fi * 0.25) * (0.5 + iAudio.x));
    vec2 cell = floor(g);
    vec2 local = fract(g) - 0.5;
    float h = hash(cell + fi * 17.0);
    float flicker = 0.5 + 0.5 * sin(iTime * (1.5 + h * 5.0) + h * 40.0);
    float band = fi < 0.5 ? iAudio.x : (fi < 1.5 ? iAudio.y : iAudio.z);
    float d = length(local);
    float dotv = smoothstep(0.06 + band * 0.28, 0.0, d) * flicker * (0.5 + band);
    col += mix(vec3(0.4, 0.9, 1.0), vec3(1.0, 0.6, 0.2), fi / 2.0) * dotv;
  }
  fragColor = vec4(col, 1.0);
}