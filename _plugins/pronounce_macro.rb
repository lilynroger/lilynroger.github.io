# _plugins/pronounce_macro.rb
require 'asciidoctor/extensions'

Jekyll.logger.info "Extension Loaded:", "phonetic (AsciiDoc inline macro)"

Asciidoctor::Extensions.register do
  inline_macro do
    named :pronounce
    match(/pronounce:([^\s\[]+)\[(.*?)\]/)

    process do |parent, target, attrs|
      site = Jekyll.sites.first
      lang = attrs['lang'] || 'fao'
      id = target

      item = site.data.dig('phonetics', lang, id) || site.data.dig('pronunciations', lang, id)
      ipa_text = attrs['ipa'] || (item && item['ipa'])

      if item && ipa_text
        default_file = "#{id}.mp3"
        file_name = item['file'] || default_file
        base_url = site.config['assets_url'].to_s.sub(%r{/+$}, '')
        audio_src = "#{base_url}/audio/pronunciations/#{lang}/#{file_name}"
        native_name = item['native'] || id

        html = %(<span class="lr-ipa-pronounce" data-audio="#{audio_src}" onclick="playPronunciation(this)" title="点击播放 #{native_name} 的发音" role="button" tabindex="0"><span class="lr-ipa-symbol">#{ipa_text}</span> <span class="sound-wave" aria-hidden="true"><i></i><i></i><i></i></span></span>)
        create_inline_pass(parent, html)

      elsif ipa_text
        html = %(<span class="lr-ipa-symbol">#{ipa_text}</span>)
        create_inline_pass(parent, html)

      else
        msg = "[MISSING IPA: #{lang}/#{id}]"
        Jekyll.logger.warn "PronounceMacro:", "未找到数据 -> #{lang}/#{id}"
        html = %(<span class="badge text-bg-danger">#{msg}</span>)
        create_inline_pass(parent, html)
      end
    end
  end
end
