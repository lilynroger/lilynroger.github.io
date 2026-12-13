# _plugins/pronounce_macro.rb
require 'asciidoctor/extensions'

Jekyll.logger.info "Extension:", "loaded Asciidoctor extension: inline macro phonetic:target[]"

Asciidoctor::Extensions.register do
  inline_macro do
    named :phonetic

    process do |parent, target, attrs|
      site = Jekyll.sites.first
      id = target
      lang = attrs['lang'].to_s.strip
      type = attrs['type'].to_s.strip || 'ipa'

      if lang.empty?
        raise ArgumentError, "phonetic_macro: missing argument 'lang' -> phonetic:#{id}[#{attrs.inspect}]"
      end

      item = site.data.dig('phonetics', lang, id)
      phonetic_text = attrs[type] || (item && item['ipa'])

      if item && phonetic_text
        default_file = "#{id}.mp3"
        file_name = item['file'] || default_file
        base_url = site.config['assets_url'].to_s.sub(%r{/+$}, '')
        audio_src = "#{base_url}/audio/pronunciations/#{lang}/#{file_name}"
        native_name = item['native'] || id

        html = %(<span class="lr-phonetic" data-audio="#{audio_src}" onclick="playPronunciation(this)" title="点击播放 #{native_name} 的发音" role="button" tabindex="0"><span class="lr-phonetic-text">#{phonetic_text}</span> <span class="sound-wave" aria-hidden="true"><i></i><i></i><i></i></span></span>)
        create_inline_pass(parent, html)

      elsif phonetic_text
        html = %(<span class="lr-phonetic-text">#{phonetic_text}</span>)
        create_inline_pass(parent, html)

      else
        raise ArgumentError, "phonetic_macro: phonetic config not found -> #{lang}/#{id}"
      end
    end
  end
end
