require 'json'
require 'set'

dir = File.dirname(__FILE__)

file_map = {}
Dir.glob(File.join(dir, '*.json')).sort.each do |filepath|
  raw = File.read(filepath, encoding: 'utf-8')
  data = JSON.parse(raw)
  next unless data['klass'] == 'Specie'

  file_map[data['dbSymbol']] = { filepath: filepath, data: data }
end

pass = 0
loop do
  pass += 1
  changed = false

  file_map.each_value do |entry|
    entry[:data]['forms'].each do |form|
      breed_moves = form['moveSet']
                      .select { |m| m['klass'] == 'BreedLearnableMove' }
                      .map    { |m| m['move'] }
      next if breed_moves.empty?

      (form['evolutions'] || []).each do |evo|
        evo_entry = file_map[evo['dbSymbol']]
        next unless evo_entry

        evo_form = evo_entry[:data]['forms'].find { |f| f['form'] == evo['form'] }
        next unless evo_form

        existing = evo_form['moveSet']
                     .select { |m| m['klass'] == 'BreedLearnableMove' }
                     .map    { |m| m['move'] }
                     .to_set

        new_moves = breed_moves.reject { |m| existing.include?(m) }
        next if new_moves.empty?

        new_moves.each do |move|
          evo_form['moveSet'] << { 'move' => move, 'klass' => 'BreedLearnableMove' }
        end

        changed = true
      end
    end
  end

  break unless changed
end

written = 0
file_map.each_value do |entry|
  File.write(entry[:filepath], JSON.pretty_generate(entry[:data]) + "\n", encoding: 'utf-8')
  written += 1
end

puts 'Fini !'
