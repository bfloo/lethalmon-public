# Events show some pictures by their English name (Map065 shows save_fr in French, save_en otherwise):
# while the texts are in Chinese or Korean, a picture named *_en is replaced by its *_zh / *_ko version
# when it exists.
# The events stay unchanged.
module Localization
  module CJKPictureLanguage
    def picture(filename, *args)
      if Localization.cjk? && filename.is_a?(String) && filename.end_with?('_en')
        localized = "#{filename.delete_suffix('_en')}_#{Localization.text_language}"
        return super(localized, *args) if picture_exist?(localized)
      end
      super
    end
  end
end

RPG::Cache.singleton_class.prepend(Localization::CJKPictureLanguage)
