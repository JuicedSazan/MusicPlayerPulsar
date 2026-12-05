// Tunnel whose speed and depth follow bass / treble.
void mainImage(out vec4 fragColor, in vec2 fragCoord){
  vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
  float r = length(p);
  float a = atan(p.y, p.x);
  float depth = 0.35 / max(r, 0.05);
  float speed = 1.0 + iAudio.x * 3.2;
  float u = a / 3.14159 + 0.5;
  float v = fract(depth - iTime * speed * 0.35);
  float rings = smoothstep(0.0, 0.45, abs(sin(v * 18.0 + iAudio.y * 6.0)));
  vec3 col = mix(vec3(0.05, 0.1, 0.3), vec3(0.95, 0.75, 0.2), rings);
  col *= 0.6 + 0.9 * (1.0 - r) * (0.3 + iAudio.w);
  fragColor = vec4(col, 1.0);
}
