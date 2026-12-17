# Lecture et écriture du Pokédex Global, fichier chiffré partagé par toutes les parties.
module PokedexGlobal
  module_function

  # Récupère l'état de jeu à emprunter pour montrer le Pokédex Global : la sauvegarde la plus
  # récente qui le partage, une partie à Pokédex local imposant aussi ses données ($randomizer).
  # À défaut, la plus récente de toutes.
  # @return [PFM::GameState, nil]
  def fetch_any_game_state
    fallback = nil
    valid_save_files.sort_by { |file| File.mtime(file) }.reverse_each do |file|
      state = load_game_state(file)
      next unless state
      return state unless local_pokedex?

      fallback ||= state
    end
    unless fallback
      log_error('Aucun fichier de sauvegarde valide trouvé.')
      return nil
    end

    return PFM.game_state = fallback
  end

  # Indique si la partie a un Pokédex local à la sauvegarde (modes speedrun et randomizer).
  # @return [Boolean]
  def local_pokedex?
    switches = PFM.game_state&.game_switches
    return false unless switches

    return switches[Yuki::Sw::SPEEDRUN_MODE] == true || switches[Yuki::Sw::RANDOMIZER_MODE] == true
  end

  # Charge et importe le Pokédex Global depuis le fichier chiffré.
  # @param force [Boolean] lit le Global même pour une partie à Pokédex local
  def load_pokedex_info(force: false)
    return if local_pokedex? && !force

    file_path = pokedex_data_file_path
    discard_orphan_temporary(file_path)
    payload = read_payload(file_path)
    if payload.nil?
      log_error(
        'Importation du Pokédex Global abandonnée : le fichier est illisible. ' \
        "Le Pokédex en mémoire est conservé en l'état. Fichier : #{file_path}"
      )
      return
    end

    return if payload.empty?

    # Fusion et non remplacement : un Global en retard sur la sauvegarde (fichier
    # perdu puis recréé, réinstallation, copie de secours) ne doit jamais vider la partie.
    import_pokedex_data(consolidate(payload, JSON.parse($pokedex.export_to_json)))
  end

  # Fusionne deux payloads puis les range selon le dex courant, sans perdre d'entrée.
  # @param existing [Hash]
  # @param incoming [Hash]
  # @return [Hash]
  def consolidate(existing, incoming)
    merged = PokedexPayload.merge(existing, incoming)
    partitioned = PokedexPayload.partition_by_scope(merged, current_dex_db_symbols)
    return PokedexFormNormalization.normalize(partitioned)
  end

  # Verse dans le fichier Global le contenu d'un autre fichier Global. Simple union : le
  # rangement selon le dex courant attend le prochain chargement d'une partie (consolidate).
  # @param source [String] fichier à absorber, sa copie de secours prenant le relais
  # @return [Boolean] false si le fichier Global n'a pas pu être mis à jour : à retenter
  def absorb_file(source)
    incoming = read_payload(source)
    return true if incoming.nil? || incoming.empty?

    path = pokedex_data_file_path
    discard_orphan_temporary(path)
    existing = read_payload(path)
    return false if existing.nil?

    return write_payload_atomically(path, PokedexPayload.merge(existing, incoming).to_json)
  end

  # Supprime le temporaire laissé par une écriture interrompue.
  # @param path [String] chemin de la cible
  def discard_orphan_temporary(path)
    temporary_path = "#{path}.tmp"
    return unless File.exist?(temporary_path)

    log_info("Temporaire orphelin du Pokédex Global supprimé : #{temporary_path}")
    discard_file(temporary_path)
  end

  # Nom de fichier de sauvegarde de base, sans le suffixe d'emplacement.
  # @return [String]
  def base_save_filename
    return GamePlay::Save.save_filename.sub(/-\d+$/, '')
  end

  # Liste les fichiers de sauvegarde valides, copies de secours exclues.
  # @return [Array<String>]
  def valid_save_files
    return Dir["#{base_save_filename}*"].reject { |file| file.end_with?('.bak') }
  end

  # Charge un état de jeu depuis le chemin fourni.
  # @param file [String]
  # @return [PFM::GameState]
  def load_game_state(file)
    return GamePlay::Save.load(file, no_load_parameter: true)
  end

  # Chemin complet du fichier de données du Pokédex Global.
  # @return [String]
  def pokedex_data_file_path
    return File.join(GamePlay::Save.save_root_path, 'GlobalPokedex.dat')
  end

  # Indique si le fichier existe.
  # @param path [String]
  # @return [Boolean]
  def file_exists?(path)
    return File.exist?(path)
  end

  # Indique si des données du Pokédex Global sont présentes sur disque.
  # @return [Boolean]
  def pokedex_data_available?
    path = pokedex_data_file_path
    return true if file_exists?(path)

    return file_exists?(backup_path_for(path))
  end

  # Chemin de la copie de secours associée à une cible.
  # @param path [String]
  # @return [String]
  def backup_path_for(path)
    return "#{path}.bak"
  end

  # Lit le payload du Pokédex Global, copie de secours comprise.
  # @param path [String]
  # @return [Hash] payload lu, ou hash vide si aucune donnée exploitable n'est disponible
  #   (première partie, ou cible absente et copie de secours elle-même indécodable)
  # @return [nil] si la cible est illisible et qu'aucune copie de secours ne peut
  #   la remplacer : l'appelant doit alors renoncer à écrire
  def read_payload(path)
    if File.exist?(path)
      payload = decode_payload(path)
      return payload unless payload.nil?

      return recover_from_corrupted_target(path)
    end

    backup_path = backup_path_for(path)
    return {} unless File.exist?(backup_path)

    recovered = decode_payload(backup_path)
    if recovered.nil?
      log_error("Pokédex Global absent et copie de secours illisible : #{backup_path}")
      return {}
    end

    log_info("Pokédex Global absent : données récupérées depuis la copie de secours #{backup_path}.")
    return recovered
  end

  # Se rabat sur la copie de secours quand la cible existe mais est illisible.
  # @param path [String] chemin de la cible corrompue
  # @return [Hash] payload de la copie de secours si la reprise a abouti
  # @return [nil] si aucune reprise n'est possible
  def recover_from_corrupted_target(path)
    backup_path = backup_path_for(path)
    recovered = File.exist?(backup_path) ? decode_payload(backup_path) : nil
    if recovered.nil?
      log_error(
        'Pokédex Global illisible et aucune copie de secours exploitable : lecture abandonnée. ' \
        "Le fichier est conservé en l'état pour analyse : #{path}"
      )
      return nil
    end

    quarantine_path = quarantine_corrupted_target(path)
    return nil unless quarantine_path

    log_error(
      "Pokédex Global illisible : le fichier a été mis de côté sous #{quarantine_path} et les " \
      "données ont été récupérées depuis la copie de secours #{backup_path}."
    )
    return recovered
  end

  # Déplace la cible corrompue sous un nom horodaté, sans jamais rien supprimer.
  # @param path [String]
  # @return [String, nil] le chemin retenu, ou nil si le déplacement a échoué
  def quarantine_corrupted_target(path)
    quarantine_path = available_quarantine_path(path)
    File.rename(path, quarantine_path)
    return quarantine_path
  rescue SystemCallError => e
    log_error("Mise de côté du Pokédex Global corrompu impossible : #{e.message}")
    return nil
  end

  # Premier nom de mise de côté libre pour une cible donnée.
  # @param path [String]
  # @return [String]
  def available_quarantine_path(path)
    stamp = Time.now.strftime('%Y%m%d-%H%M%S-%L')
    candidate = "#{path}.#{stamp}.corrupt"
    return candidate unless File.exist?(candidate)

    index = 1
    index += 1 while File.exist?(candidate = "#{path}.#{stamp}-#{index}.corrupt")
    return candidate
  end

  # Déchiffre et valide un fichier de payload, sans aucune notion de secours.
  # @param path [String]
  # @return [Hash] payload décodé, ou hash vide si le fichier est absent
  # @return [nil] si le fichier existe mais ne peut être ni lu ni décodé
  def decode_payload(path)
    return {} unless File.exist?(path)

    raw = EncryptedDataFile.load_encrypted(path, 0x13371337)
    unless raw
      log_error("GlobalPokedex.dat présent mais illisible (déchiffrement impossible) : #{path}")
      return nil
    end

    parsed = JSON.parse(raw)
    unless parsed.is_a?(Hash)
      log_error("GlobalPokedex.dat présent mais invalide : #{parsed.class} au lieu d'un Hash.")
      return nil
    end

    return parsed
  rescue JSON::ParserError => e
    log_error("GlobalPokedex.dat présent mais illisible (JSON invalide) : #{e.message}")
    return nil
  end

  # Liste des db_symbols du dex courant, en chaînes.
  # @return [Array<String>]
  def current_dex_db_symbols
    dex = data_dex($pokedex.variant)
    return [] unless dex

    return dex.creatures.map { |creature| creature.db_symbol.to_s }
  end

  # Fusionne l'état courant dans le fichier Global puis l'écrit.
  def update_pokedex_info
    return if local_pokedex?

    path = pokedex_data_file_path

    existing = read_payload(path)
    if existing.nil?
      log_error(
        'Écriture du Pokédex Global abandonnée : le fichier existant est illisible et aurait ' \
        "été écrasé par un état appauvri. Fichier conservé en l'état : #{path}"
      )
      return
    end

    normalized = consolidate(existing, JSON.parse($pokedex.export_to_json))

    return unless write_payload_atomically(path, normalized.to_json)

    log_info('Pokédex Global sauvegardé avec succès.')
  end

  # Écrit le payload en trois étapes, sans jamais pouvoir laisser le joueur sans données.
  # @param path [String] chemin cible
  # @param json_content [String] payload sérialisé
  # @return [Boolean] true si la cible a bien été remplacée
  def write_payload_atomically(path, json_content)
    temporary_path = "#{path}.tmp"
    backup_path = backup_path_for(path)

    return false unless stage_temporary_payload(temporary_path, json_content)
    return false unless rotate_target_to_backup(path, backup_path, temporary_path)

    return publish_temporary_payload(temporary_path, path, backup_path)
  end

  # Étape 1 — écrit le nouveau contenu à côté de la cible, puis le relit pour validation.
  # @param temporary_path [String]
  # @param json_content [String]
  # @return [Boolean] true si le temporaire est prêt à être publié
  def stage_temporary_payload(temporary_path, json_content)
    EncryptedDataFile.save_encrypted(temporary_path, json_content, 0x13371337)
    return true if readable_payload_file?(temporary_path)

    log_error("Écriture du Pokédex Global abandonnée : le fichier temporaire est illisible : #{temporary_path}")
    discard_file(temporary_path)
    return false
  rescue SystemCallError => e
    log_error("Écriture du fichier temporaire du Pokédex Global impossible : #{e.message}")
    discard_file(temporary_path)
    return false
  end

  # Étape 2 — fait de la cible actuelle la nouvelle copie de secours.
  # @param path [String]
  # @param backup_path [String]
  # @param temporary_path [String]
  # @return [Boolean] true si l'on peut passer à la publication du temporaire
  def rotate_target_to_backup(path, backup_path, temporary_path)
    return true unless File.exist?(path)

    unless readable_payload_file?(path)
      log_error("Rotation de la copie de secours abandonnée : la cible est illisible : #{path}")
      discard_file(temporary_path)
      return false
    end

    File.rename(path, backup_path)
    return true
  rescue SystemCallError => e
    log_error("Rotation de la copie de secours du Pokédex Global impossible : #{e.message}")
    discard_file(temporary_path)
    return false
  end

  # Étape 3 — publie le temporaire sous le nom de la cible.
  # @param temporary_path [String]
  # @param path [String]
  # @param backup_path [String]
  # @return [Boolean] true si la cible a bien été remplacée
  def publish_temporary_payload(temporary_path, path, backup_path)
    File.rename(temporary_path, path)
    return true
  rescue SystemCallError => e
    log_error("Publication du Pokédex Global impossible : #{e.message}")
    restore_target_from_backup(path, backup_path)
    discard_file(temporary_path)
    return false
  end

  # Remet la copie de secours sous le nom de la cible après une publication ratée.
  # @param path [String]
  # @param backup_path [String]
  def restore_target_from_backup(path, backup_path)
    return if File.exist?(path)
    return unless File.exist?(backup_path)

    File.rename(backup_path, path)
    log_info('Pokédex Global restauré depuis la copie de secours après échec de publication.')
  rescue SystemCallError => e
    log_error(
      'Restauration du Pokédex Global impossible ; la copie de secours reste la donnée de ' \
      "référence et sera récupérée au prochain chargement : #{e.message}"
    )
  end

  # Supprime un fichier s'il existe, sans jamais faire échouer l'appelant.
  # @param path [String]
  def discard_file(path)
    File.delete(path) if File.exist?(path)
  rescue SystemCallError => e
    log_error("Suppression impossible de #{path} : #{e.message}")
  end

  # Indique si le fichier existe et se déchiffre en un payload conforme.
  # @param path [String]
  # @return [Boolean]
  def readable_payload_file?(path)
    return false unless File.exist?(path)

    return !decode_payload(path).nil?
  end

  # Importe le payload déjà validé dans le Pokédex.
  # @param data [Hash] payload validé par read_payload
  def import_pokedex_data(data)
    $pokedex.import_from_json(data.to_json)
    log_info('Données du Pokédex Global importées avec succès.')
  end
end
