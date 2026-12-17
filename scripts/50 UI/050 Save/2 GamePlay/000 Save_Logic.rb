require 'fileutils'

module GamePlay
  class Save
    class << self
      # Delete a save file (and its .bak) by index.
      # Before deleting, attempts to back up the save to the deleted_saves folder.
      # If the backup fails for any reason, the deletion proceeds silently anyway.
      #
      # @param index [Integer] index of the save to delete
      def delete(index)
        filename = save_file_path(index)
        backup_to_deleted_saves(filename)
        delete_file(filename)
        delete_file("#{filename}.bak")
      end

      private

      # Backs up the save file (and its .bak) to the deleted_saves folder
      # before deletion. The backup filename includes a timestamp to avoid
      # overwriting previous backups of saves with the same index.
      #
      # Example:
      #   Pokemon_Party-5  =>  deleted_saves/Pokemon_Party-5_20260627-143022
      #   Pokemon_Party-5.bak  =>  deleted_saves/Pokemon_Party-5_20260627-143022.bak
      #
      # If the backup fails for any reason, we proceed silently —
      # the deletion will still happen.
      #
      # @param filename [String] The full path of the save file to back up.
      # @return [void]
      def backup_to_deleted_saves(filename)
        return unless File.exist?(filename)

        deleted_dir = deleted_saves_path
        ensure_directory(deleted_dir)

        timestamp = Time.now.strftime('%Y%m%d-%H%M%S')
        base_name = File.basename(filename)
        backup_name = "#{base_name}_#{timestamp}"
        backup_path = File.join(deleted_dir, backup_name)

        copy_file(filename, backup_path)
        copy_file("#{filename}.bak", "#{backup_path}.bak")
      rescue StandardError
        # Backup failed — we proceed with deletion anyway
      end

      # Returns the path to the deleted_saves directory,
      # located inside the save root folder.
      #
      # @return [String]
      def deleted_saves_path
        File.join(normalized_save_root_path, 'deleted_saves')
      end

      # Creates the directory at the given path if it doesn't already exist.
      #
      # @param path [String]
      # @return [void]
      def ensure_directory(path)
        FileUtils.mkdir_p(path) unless Dir.exist?(path)
      end

      # Copies a file to the destination path, only if the source file exists.
      #
      # @param source [String]
      # @param destination [String]
      # @return [void]
      def copy_file(source, destination)
        return unless File.exist?(source)

        FileUtils.cp(source, destination)
      end

      # Returns the file path for a save file based on the given index.
      #
      # If single save mode is enabled in the configuration, returns the default save filename.
      # Otherwise, constructs a file path for multiple save slots using the root save directory,
      # a game-specific folder prefix, a base filename, and the provided index.
      #
      # @param index [Integer] The save slot index.
      # @return [String] The full file path for the save file.
      def save_file_path(index)
        if Configs.save_config.single_save?
          save_filename
        else
          root = normalized_save_root_path
          game_name = game_folder_prefix(root)
          base_filename = Configs.save_config.base_filename
          full_name = format(MULTI_SAVE_FORMAT, base_filename, index)
          File.join(root, "#{game_name}#{full_name}")
        end
      end

      # Returns the normalized save root path as a UTF-8 encoded string with forward slashes.
      #
      # @return [String] The normalized and UTF-8 encoded save root path.
      def normalized_save_root_path
        save_root_path.tr('\\', '/').encode(Encoding::UTF_8)
      end

      # Returns a folder prefix for game saves based on the provided root path.
      #
      # @param root [String] The root path to check.
      # @return [String] The folder prefix for game saves.
      def game_folder_prefix(root)
        root.start_with?('.') ? '' : ".#{Configs.infos.game_title}/"
      end

      # Deletes the file at the specified path if it exists.
      #
      # @param path [String] The path to the file to be deleted.
      # @return [void]
      def delete_file(path)
        File.delete(path) if File.exist?(path)
      end
    end
  end
end