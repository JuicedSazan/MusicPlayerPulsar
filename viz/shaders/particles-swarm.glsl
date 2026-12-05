// Hash-based particle field; size and brightness follow the spectrum.
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 uv = fragCoord / iResolution.y;
  vec3 col = vec3(0.01, 0.01, 0.03);
  for (int i = 0; i < 3; i++){
    float fi = float(i);
    vec2 g = uv * (8.0 + fi * 6.0);
    vec2 cell = floor(g);
    vec2 local = fract(g) - 0.5;
    float h = hash(cell + fi * 17.0);
    float flicker = 0.5 + 0.5 * sin(iTime * (1.0 + h * 4.0) + h * 40.0);
    float spec = texture2D(iChannel0, vec2(h, 0.5)).r;
    float d = length(local);
    float dotv = smoothstep(0.08 + spec * 0.3, 0.0, d) * flicker;
    col += mix(vec3(0.4, 0.9, 1.0), vec3(1.0, 0.6, 0.2), fi / 2.0) * dotv;
  }
  fragColor = vec4(col, 1.0);
}
