module EncryptedDataFile
  module_function

  # Encrypts the content using a XOR key and saves it to a binary file.
  # @param file_path [String] the path to the file
  # @param content [String] the content to encrypt (JSON or other)
  # @param key [Integer] the XOR encryption key
  def save_encrypted(file_path, content, key)
    data = content.dup.force_encoding(Encoding::ASCII_8BIT)
    data << "\x00\x00\x00"
    encrypted = data.unpack('I*').map { |i| i ^ key }.pack('I*')
    File.binwrite(file_path, encrypted)
  end

  # Loads and decrypts a binary file using a XOR key.
  # @param file_path [String] the path to the encrypted file
  # @param key [Integer] the XOR decryption key
  # @return [String, nil] decrypted content or nil if an error occurred
  def load_encrypted(file_path, key)
    return nil unless File.exist?(file_path)

    data = File.binread(file_path)
    decrypted = data.unpack('I*').map { |i| i ^ key }.pack('I*')
    decrypted.force_encoding(Encoding::UTF_8).sub(/\x00{0,3}\z/, '')
  rescue StandardError => e
    puts "Erreur de chargement de fichier crypté : #{e.message}"
    nil
  end
end
