// Ondulation horizontale d'un sprite de combattant (effet « vague » psychique, façon Psyko GBA).
// Chaque ligne du sprite est décalée horizontalement par une sinusoïde qui parcourt sa hauteur
// et défile dans le temps.
//
// Enregistré avec color_process / tone_process / alpha_process (voir 00 Helpers/003 SpriteWave.rb) :
// les uniformes `color` et `tone` et la prise en compte de l'opacité sont injectés automatiquement
// par Shader.register et ne doivent surtout pas être redéclarés ici (double déclaration = shader
// qui ne compile pas). C'est ce qui préserve le flash rouge des dégâts et les fondus sur le sprite.

uniform sampler2D texture;
// Temps écoulé depuis le début de l'effet, en secondes
uniform float wave_time;
// Décalage horizontal maximal, en fraction de la largeur du sprite (0.03 = 3 %)
uniform float wave_amplitude;
// Nombre d'ondulations visibles sur la hauteur du sprite
uniform float wave_frequency;
// Vitesse de défilement de l'onde, en tours par seconde
uniform float wave_speed;

const float TWO_PI = 6.283185307179586;

void main() {
  vec2 uv = gl_TexCoord[0].xy;
  uv.x += sin(uv.y * wave_frequency * TWO_PI + wave_time * wave_speed * TWO_PI) * wave_amplitude;
  // Le battler occupe toute sa texture (PokemonSprite est un Sprite simple, pas une SpriteSheet) :
  // borner l'échantillonnage suffit à garantir qu'on ne lit jamais en dehors de l'image.
  vec4 frag = texture2D(texture, vec2(clamp(uv.x, 0.0, 1.0), uv.y));
  gl_FragColor = frag;
}
