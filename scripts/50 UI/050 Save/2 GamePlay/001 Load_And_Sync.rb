module GamePlay
  class Load
    # Une save lue a disparu avant d'être recopiée : une autre instance du jeu ouverte en même temps
    # renumérote ses saves (cleanup_old_saves puis restore_valid_saves) au même moment
    class SaveVanished < StandardError; end

    # Temps laissé à l'autre instance pour finir de réécrire ses saves, en secondes
    OTHER_INSTANCE_DELAY = 0.5

    private

    # Liste les saves en les renumérotant de 1 à n. Si une autre instance du jeu renumérote les
    # siennes au même moment (Errno::ENOENT, rapport de crash 1.7.3, menu Sauvegarder), rien n'a encore
    # été supprimé ni réécrit ici : on laisse l'autre instance finir, puis on liste les saves là où
    # elles sont, sans rien déplacer (renuméroter pendant qu'elle écrit pourrait écraser une save).
    def load_all_saves
      return load_and_sync_saves
    rescue SaveVanished
      log_error('Saves renumérotées par une autre instance du jeu : liste affichée sans renumérotation')
      sleep(OTHER_INSTANCE_DELAY)
      return load_saves_in_place
    end

    def load_and_sync_saves
      current_index = Save.save_index
      current_game_state = PFM.game_state
      Save.save_index = 0

      base_filename = Save.save_filename

      indices = fetch_save_indices(base_filename)
      indices = filter_indices_by_limit(indices) unless Configs.save_config.unlimited_saves?

      valid_saves, valid_files_data, valid_bak_data = process_save_indices(indices, base_filename)

      cleanup_old_saves(indices, base_filename)
      restore_valid_saves(valid_files_data, valid_bak_data, base_filename)

      valid_saves
    ensure
      Save.save_index = current_index
      $pokemon_party = PFM.game_state = current_game_state
    end

    # Liste les saves à leur emplacement actuel, sans rien déplacer ni supprimer (comme PSDK) : un
    # emplacement vide ou illisible est nil
    def load_saves_in_place
      current_index = Save.save_index
      current_game_state = PFM.game_state
      Save.save_index = 0
      indices = fetch_save_indices(Save.save_filename)
      indices = filter_indices_by_limit(indices) unless Configs.save_config.unlimited_saves?
      (indices.max || 0).times.map do |i|
        Save.save_index = i + 1
        Save.load(no_load_parameter: true)
      end
    ensure
      Save.save_index = current_index
      $pokemon_party = PFM.game_state = current_game_state
    end

    def fetch_save_indices(base_filename)
      all_files = Dir["#{base_filename}*"]
      save_files = all_files.reject { |f| f.end_with?('.bak') }
      save_files.map { |f| f.sub(base_filename, '').gsub(/[^0-9]/, '').to_i }.uniq.sort
    end

    def filter_indices_by_limit(indices)
      max_count = Configs.save_config.maximum_save_count
      indices.select { |i| i <= max_count }
    end

    def process_save_indices(indices, base_filename)
      valid_saves = []
      valid_files_data = []
      valid_bak_data = []

      indices.each do |i|
        Save.save_index = i
        data = Save.load(no_load_parameter: true)
        filename = build_save_filename(base_filename, i)
        bak_filename = "#{filename}.bak"

        if data
          raise SaveVanished unless (file_data = safe_binread(filename))

          valid_saves << data
          valid_files_data << file_data
          valid_bak_data << safe_binread(bak_filename)
        else
          delete_file(filename)
          delete_file(bak_filename)
        end
      end

      [valid_saves, valid_files_data, valid_bak_data]
    end

    def cleanup_old_saves(indices, base_filename)
      indices.each do |i|
        filename = build_save_filename(base_filename, i)
        bak_filename = "#{filename}.bak"
        delete_file(filename)
        delete_file(bak_filename)
      end
    end

    def restore_valid_saves(valid_files_data, valid_bak_data, base_filename)
      valid_files_data.each_with_index do |data, idx|
        new_filename = build_save_filename(base_filename, idx + 1)
        File.binwrite(new_filename, data)
        if valid_bak_data[idx]
          new_bak_filename = "#{new_filename}.bak"
          File.binwrite(new_bak_filename, valid_bak_data[idx])
        end
      end
    end

    def build_save_filename(base_filename, index)
      format(Save::MULTI_SAVE_FORMAT, base_filename, index)
    end

    def safe_binread(filename)
      return nil unless File.exist?(filename)

      File.binread(filename)
    rescue StandardError
      nil
    end

    def delete_file(filename)
      File.delete(filename) if File.exist?(filename)
    rescue Errno::ENOENT
      # Une autre instance a déjà supprimé ce fichier, on ignore
    rescue Errno::EACCES
      # Une autre instance a ce fichier ouvert, on ne peut pas le supprimer
    end
  end
end
