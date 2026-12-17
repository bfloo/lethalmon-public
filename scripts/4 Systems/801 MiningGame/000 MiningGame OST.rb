module GamePlay
  class MiningGame < BaseCleanUpdate::FrameBalanced
    remove_const :DEFAULT_MUSIC
    DEFAULT_MUSIC = 'audio/bgm/DPPT 088 Underground Passage'
  end
end