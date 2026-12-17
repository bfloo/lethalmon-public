// Distorsion permanente et diffuse du décor de Trick Room.
//
// Toute la grille frémit en continu, sans qu'on puisse y lire un motif de vague : la pièce n'est
// jamais tout à fait stable, comme vue à travers quelque chose. C'est le remplaçant de la première
// version en « goutte » (un anneau se propageant depuis un point), dont la logique localisée
// rendait l'effet inégal — Flo : « il faudrait que toute la grille subisse de petites distorsions,
// un peu en permanence […] mais plutôt avoir l'impression que cette distorsion est aléatoire ».
//
// ── COMMENT ON OBTIENT DE L'ALÉATOIRE SANS ALÉATOIRE ──────────────────────────────────────────
// Il n'y a ni bruit ni texture de perturbation ici, seulement quatre sinusoïdes superposées. Le
// truc tient dans le choix des nombres : leurs FRÉQUENCES SONT NON HARMONIQUES (7.3, 11.7, 5.1,
// 9.4) et leurs VITESSES toutes différentes, dont deux négatives. Aucune n'étant un multiple
// simple d'une autre, la somme ne se répète pas à une échelle perceptible — l'œil n'y accroche
// aucune période, donc il la lit comme du hasard. Des fréquences entières (4, 8, 12) donneraient
// au contraire une belle vague bien régulière, exactement ce qu'on ne veut pas.
//
// Les deux axes sont calculés avec des DÉCALAGES DE PHASE différents (`seed`), sans quoi x et y
// se déformeraient ensemble et le frémissement deviendrait une oscillation en diagonale.
//
// Enregistré avec alpha_process (voir 235 TrickRoomFieldAnimation.rb) : la gestion de l'opacité
// est injectée par Shader.register et ne doit pas être redéclarée ici — c'est ce qui laisse au
// décor ses fondus d'entrée et de sortie pendant que le shader tourne.
// Conventions imposées par Shader.register : la couleur de sortie s'appelle `frag` et la dernière
// ligne est exactement `  gl_FragColor = frag;` — les traitements sont greffés par regex dessus.

uniform sampler2D texture;
// Temps écoulé, en secondes. Avance en continu tant que le décor est là.
uniform float distortion_time;
// Vitesse d'évolution du frémissement. C'est le réglage de DISCRÉTION : l'œil détecte d'abord le
// mouvement rapide, donc ralentir suffit à faire passer l'effet à l'arrière-plan de l'attention,
// sans avoir à réduire son amplitude.
uniform float distortion_speed;
// Déplacement maximal, en fraction de la texture. Doit rester petit : c'est un frémissement.
uniform float distortion_amplitude;
// Échelle du motif : plus la valeur est haute, plus les ondulations sont serrées.
uniform float distortion_scale;
// Rapport largeur/hauteur de la texture, pour que la déformation reste isotrope.
uniform float distortion_ratio;

// Somme de quatre sinusoïdes aux fréquences volontairement non harmoniques.
// @return une valeur dans [-1, 1] environ
float turbulence(vec2 p, float t, float seed) {
  float v = sin(p.x * 7.3 + t * 0.90 + seed)
          + sin(p.y * 11.7 - t * 0.70 + seed * 1.7)
          + sin((p.x + p.y) * 5.1 + t * 1.30 + seed * 2.3)
          + sin((p.x - p.y) * 9.4 - t * 1.10 + seed * 3.1);
  return v * 0.25;
}

void main() {
  vec2 uv = gl_TexCoord[0].xy;

  // Coordonnées corrigées du rapport d'aspect : sans cela le motif serait étiré horizontalement,
  // la texture n'étant pas carrée.
  vec2 p = vec2(uv.x * distortion_ratio, uv.y) * distortion_scale;

  // Deux graines éloignées pour que les deux axes ne bougent pas de concert.
  float t = distortion_time * distortion_speed;
  vec2 offset = vec2(turbulence(p, t, 0.0),
                     turbulence(p, t, 17.3));

  uv += vec2(offset.x / distortion_ratio, offset.y) * distortion_amplitude;

  vec4 frag = texture2D(texture, clamp(uv, 0.0, 1.0));
  gl_FragColor = frag;
}
