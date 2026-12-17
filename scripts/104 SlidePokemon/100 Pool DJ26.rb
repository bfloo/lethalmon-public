# Zone de spawn du DJ26 (3-GN738, biome rocky), map 117.
# Les espèces ci-dessous sont un point de départ thématique : ajuste les pools
# palier par palier (index = nombre de badges, clampé sur le plus haut défini).
SlidePokemon.register(
  map_id: 117,
  system_tag: :DJ26_Slide,
  terrain_tag: 1, # mets nil pour autoriser tous les terrain_tag
  steps_per_encounter: 25, # pas de donjon coûtés par rencontre (0 = aucun)
  steps_per_loop: 25, # pas de donjon facturés à chaque bouclage de la pente
  # Pokéball au sol : le nombre d'events slot posés en RMXP fixe combien il y en a à la fois.
  # Son contenu est tiré au ramassage : steps_chance % du temps des pas, sinon un objet.
  pickup: { steps_chance: 10, steps_variable_id: 996, steps_count: 30, item_steps_cost: 10 },
  # Niveaux par nombre de badges (médiane des groupes Studio des donjons ; au-delà, la dernière plage sert),
  # 2 niveaux en dessous à 0 pas dans le donjon, 2 au-dessus à 400 pas ou plus.
  levels: [5..7, 14..16, 22..24, 34..37, 42..45, 49..51],
  level_progress: { steps: 400, start: -2, end: 2 },
  # Chaque palier de badge peut soit rester un array plat (tirage uniforme), soit passer par des
  # tiers de rareté dont les % évoluent linéairement entre 0 pas (start) et max_steps pas (end).
  pool: {
    0 => {
      max_steps: 400,
      tiers: [
        { start: 50, end: 15, pool: [:scatterbug, :skitty, :hoothoot] },
        { start: 30, end: 30, pool: [:scatterbug, :gossifleur, :snubbull, :milcery] },
        { start: 14, end: 25, pool: [:yamper, [:yamask, 1], :nickit] },
        { start: 5, end: 18, pool: [[:voltorb, 1], :espurr, :emolga, :morpeko] },
        { start: 1, end: 12, pool: [:grookey, :emolga, :chespin] },
      ],
    },
    1 => {
      max_steps: 400,
      tiers: [
        { start: 50, end: 15, pool: [:scatterbug, :skitty, :hoothoot] },
        { start: 30, end: 30, pool: [:gossifleur, :snubbull, :milcery, :spewpa, :yamper] },
        { start: 14, end: 25, pool: [:dedenne, [:yamask, 1], :nickit, :rufflet, :emolga] },
        { start: 5, end: 18, pool: [[:voltorb, 1], :espurr, :smeargle, :chatot, :morpeko] },
        { start: 1, end: 12, pool: [:grookey, :sigilyph, :chespin] },
      ],
    },
    2 => {
      max_steps: 400,
      tiers: [
        { start: 50, end: 15, pool: [:spewpa, :skitty, :hoothoot] },
        { start: 30, end: 30, pool: [:eldegoss, :granbull, :alcremie, :yamper, :vivillon, :emolga, :morpeko] },
        { start: 14, end: 25, pool: [:dedenne, [:yamask, 1], :nickit, :rufflet, :chatot, :smeargle, :emolga, :morpeko] },
        { start: 5, end: 18, pool: [[:voltorb, 1], :meowstic, :sigilyph] },
        { start: 1, end: 12, pool: [:thwackey, :mimikyu, :quilladin] },
      ],
    },
    3 => {
      max_steps: 450,
      tiers: [
        { start: 50, end: 15, pool: [:vivillon, :delcatty, :noctowl, :eldegoss, :emolga] },
        { start: 30, end: 30, pool: [:granbull, :alcremie, :dedenne, :smeargle, :thievul, :emolga, :morpeko] },
        { start: 14, end: 25, pool: [:boltund, [:yamask, 1], :thievul, :rufflet, :chatot, :sigilyph, :morpeko] },
        { start: 5, end: 18, pool: [[:electrode, 1], :meowstic, :hawlucha, :tauros, :mimikyu] },
        { start: 1, end: 12, pool: [:thwackey, :mimikyu, :minior, :quilladin] },
      ],
    },
    4 => {
      max_steps: 450,
      tiers: [
        { start: 50, end: 15, pool: [:vivillon, :delcatty, :noctowl, :smeargle, :eldegoss, :emolga] },
        { start: 30, end: 30, pool: [ :granbull, :alcremie, :dedenne, :thievul, :sigilyph, :chatot, :emolga] },
        { start: 14, end: 25, pool: [:boltund, :runerigus, :thievul, :braviary, :tauros, :meowstic, :morpeko] },
        { start: 5, end: 18, pool: [[:electrode, 1], :meowstic, :hawlucha, :mimikyu] },
        { start: 1, end: 12, pool: [:rillaboom, :mimikyu, :minior, :chesnaught] },
      ],
    },
    5 => {
      max_steps: 600,
      tiers: [
        { start: 50, end: 15, pool: [:vivillon, :delcatty, :noctowl, :smeargle, :eldegoss, :emolga] },
        { start: 30, end: 30, pool: [:granbull, :alcremie, :dedenne, :thievul, :sigilyph, :chatot, :morpeko] },
        { start: 14, end: 25, pool: [:boltund, :runerigus, :braviary, :tauros, :meowstic, :morpeko] },
        { start: 5, end: 18, pool: [[:electrode, 1], :meowstic, :hawlucha, :mimikyu] },
        { start: 1, end: 11, pool: [:rillaboom, :mimikyu, :minior, :chesnaught]},
        { start: 0, end: 1, pool: [:zeraora]},
      ],
    },
  }
)
