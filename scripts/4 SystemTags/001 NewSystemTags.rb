module GameData
  module SystemTags
    TempTag = gen 0, 12
    DarkGrass = gen 1, 12
    FlowerGrass = gen 2, 12
    DeepSand = gen 3, 12
    WaterGrass = gen 4, 12
    OrangeGrass = gen 5, 12
    DJ26_Slide = gen 6, 12

    alias_method :psdk_system_tag_db_symbol, :system_tag_db_symbol
    module_function :psdk_system_tag_db_symbol

    module_function

    def system_tag_db_symbol(system_tag)
      return :custom_temptag if system_tag == TempTag
      return :custom_darkgrass if system_tag == DarkGrass
      return :custom_flowergrass if system_tag == FlowerGrass
      return :custom_deepsand if system_tag == DeepSand
      return :custom_watergrass if system_tag == WaterGrass
      return :custom_orange_grass if system_tag == OrangeGrass
      return :custom_dj26_slide if system_tag == DJ26_Slide
      return psdk_system_tag_db_symbol(system_tag)
    end
  end
end
module CustomSystemTagsOverwrites
  # Return the zone type
  # @param ice_prio [Boolean] when on snow for background, return ice ID if player is on ice
  # @return [Integer] 1 = tall grass, 2 = taller grass, 3 = cave, 4 = mount, 5 = sand, 6 = pond, 7 = sea, 8 = underwater, 9 = snow, 10 = ice, 0 = building
  def get_zone_type(ice_prio = false)
    return 11 if custom_temptag?
    return 12 if custom_darkgrass?
    return 13 if custom_flowergrass?
    return 14 if custom_deepsand?
    return 15 if custom_watergrass?
    return 16 if custom_orange_grass?
    return super(ice_prio)
  end

  # Is the player in a TempTag?
  # @return [Boolean]
  def custom_temptag?
    return @game_state.game_player.system_tag == GameData::SystemTags::TempTag
  end
  # Is the player in a DarkGrass ?
  # @return [Boolean]
  def custom_darkgrass?
    return @game_state.game_player.system_tag == GameData::SystemTags::DarkGrass
  end
  # Is the player in a FlowerGrass ?
  # @return [Boolean]
  def custom_flowergrass?
    return @game_state.game_player.system_tag == GameData::SystemTags::FlowerGrass
  end

  # Is the player in a DeepSand ?
  # @return [Boolean]
  def custom_deepsand?
    return @game_state.game_player.system_tag == GameData::SystemTags::DeepSand
  end

  # Is the player in a WaterGrass ?
  # @return [Boolean]
  def custom_watergrass?
    return @game_state.game_player.system_tag == GameData::SystemTags::WaterGrass
  end

  # Is the player in a OrangeGrass ?
  # @return [Boolean]
  def custom_orange_grass?
    return @game_state.game_player.system_tag == GameData::SystemTags::OrangeGrass
  end

  # Convert a system_tag to a zone_type
  # @param system_tag [Integer] the system tag
  # @return [Integer] same as get_zone_type
  def convert_zone_type(system_tag)
    return 11 if system_tag == GameData::SystemTags::TempTag
    return 12 if system_tag == GameData::SystemTags::DarkGrass
    return 13 if system_tag == GameData::SystemTags::FlowerGrass
    return 14 if system_tag == GameData::SystemTags::DeepSand
    return 15 if system_tag == GameData::SystemTags::WaterGrass
    return 16 if system_tag == GameData::SystemTags::OrangeGrass
    return super(system_tag)
  end
end

PFM::Environment.prepend(CustomSystemTagsOverwrites)

class Game_Map
  TERRAIN_TAGS_TABLE[GameData::SystemTags::DarkGrass] = :grass
  TERRAIN_TAGS_TABLE[GameData::SystemTags::FlowerGrass] = :grass
  TERRAIN_TAGS_TABLE[GameData::SystemTags::DeepSand] = :shallow_water
  TERRAIN_TAGS_TABLE[GameData::SystemTags::WaterGrass] = :grass
  TERRAIN_TAGS_TABLE[GameData::SystemTags::OrangeGrass] = :grass
end