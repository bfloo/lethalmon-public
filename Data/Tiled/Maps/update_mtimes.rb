require 'fileutils'

# Function to update modification time (mtime) recursively
def update_mtimes(directory)
  Dir.glob(File.join(directory, '*')).each do |entry|
    if File.directory?(entry)
      update_mtimes(entry) # Recursive call for subdirectories
    else
      File.utime(File.atime(entry), Time.now, entry)
      puts "Updated mtime for #{entry}"
    end
  end
end

# Get the path to the current directory of the script
current_directory = File.dirname(__FILE__)

# Call the function to update mtimes recursively
update_mtimes(current_directory)

puts "Modification times updated for all files in the directory and its subdirectories."