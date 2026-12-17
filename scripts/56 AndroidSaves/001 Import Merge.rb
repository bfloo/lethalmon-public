# L'import de saves de l'appli Android (bouton outils de la manette > Settings > Saves) remplace
# tout : saves, GlobalPokedex.dat et GlobalHallOfFame.dat partent dans SavesBackup/<date>/, à côté
# de Release/. Or ce dossier est privé, sans écran de restauration, et seul le jeu sait fusionner
# les fichiers Global, qui cumulent ce que le joueur a obtenu sur toutes ses parties. Au lancement
# suivant, on reverse donc chaque sauvegarde : les Global dans ceux en place, les saves dans des
# slots libres. Le joueur supprime celles dont il ne veut plus ; une save perdue ne revient pas.
# Chaque étape laisse sa trace dans le dossier, celle de l'appli (.saves_imported) étant effacée
# avant que le jeu ne démarre. La sauvegarde garde sa copie : l'écran de chargement supprime les
# saves illisibles (GamePlay::Load#process_save_indices).
if PSDK_PLATFORM == :android
  module Lethalmon
    module SaveImportMerge
      # Dossier des sauvegardes, dans le dossier d'exécution de l'appli (ControlsActivity.BACKUP_DIR)
      BACKUP_DIR = 'SavesBackup'
      # Traces des étapes faites. Séparées : un Global à retenter ne doit pas rejouer la restauration,
      # qui dupliquerait une save restaurée sur laquelle le joueur a sauvegardé entre-temps
      GLOBALS_MARKER = '.globals_merged'
      SAVES_MARKER = '.saves_restored'

      module_function

      # Reverse les sauvegardes, une fois par lancement : l'appli ferme le jeu à l'import
      def run
        return if @done

        @done = true
        backups.each do |backup|
          once(backup, GLOBALS_MARKER) { merge_globals(backup) }
          once(backup, SAVES_MARKER) { restore_saves(backup) }
        end
      rescue StandardError => e
        # Ne doit pas empêcher de jouer : ce qui reste sera repris au prochain lancement
        log_error("Reprise des données après un import impossible : #{e.message}")
      end

      # @return [Array<String>] dossiers de sauvegarde laissés par les imports, du plus ancien au plus récent
      def backups
        root = File.join(ENV['RGSS_EXECUTION_LOCATION'].to_s, BACKUP_DIR)
        return [] unless File.directory?(root)

        return Dir.children(root).sort.map { |name| File.join(root, name) }.select { |path| File.directory?(path) }
      end

      # Fait une étape si sa trace est absente, et la pose si l'étape a abouti.
      # @param backup [String] dossier de sauvegarde
      # @param marker [String] nom de la trace
      # @yieldreturn [Boolean] true si l'étape a abouti
      def once(backup, marker)
        path = File.join(backup, marker)
        return if File.exist?(path)

        File.write(path, Time.now.to_i.to_s) if yield
      end

      # @param backup [String] dossier de sauvegarde
      # @return [Boolean] false s'il faudra retenter
      def merge_globals(backup)
        return false unless PokedexGlobal.absorb_file(File.join(backup, 'GlobalPokedex.dat'))

        GlobalHallOfFame.absorb_file(File.join(backup, 'GlobalHallOfFame.dat'))
        return true
      end

      # Copie les saves dans des slots libres, sauf celles déjà en place à l'octet près (ZIP exporté
      # depuis ce téléphone puis réimporté). Le fichier .bak suit sa save, écrite en dernier.
      # @param backup [String] dossier de sauvegarde
      # @return [Boolean] true
      def restore_saves(backup)
        base = PokedexGlobal.base_save_filename
        in_place = PokedexGlobal.valid_save_files
        contents = in_place.map { |file| File.binread(file) }
        slot = in_place.map { |file| slot_of(file) }.max.to_i
        backup_saves(backup).each do |file|
          data = File.binread(file)
          next if contents.include?(data)

          slot += 1
          target = format(GamePlay::Save::MULTI_SAVE_FORMAT, base, slot)
          IO.copy_stream("#{file}.bak", "#{target}.bak") if File.exist?("#{file}.bak")
          File.binwrite(target, data)
          contents << data
        end
        return true
      end

      # @param backup [String] dossier de sauvegarde
      # @return [Array<String>] saves du dossier, dans l'ordre de leurs slots
      def backup_saves(backup)
        files = Dir[File.join(backup, "#{Configs.save_config.base_filename}*")]
        return files.reject { |file| file.end_with?('.bak') }.sort_by { |file| slot_of(file) }
      end

      # @param file [String] fichier de save
      # @return [Integer] numéro de son slot, 0 sans numéro
      def slot_of(file)
        return file[/\d+\z/].to_i
      end
    end
  end

  class Scene_Title
    module SaveImportMergeOnBoot
      # Avant tout le reste : TitleControls décide du bouton Pokédex selon le fichier Global
      def initialize
        Lethalmon::SaveImportMerge.run
        super
      end
    end
    prepend SaveImportMergeOnBoot
  end
end
