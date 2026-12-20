# frozen_string_literal: true

require 'asciidoctor'
require 'asciidoctor/extensions'

# ==============================================================================
# Affiliate Link Inline Macro for Jekyll + Asciidoctor
#
# Usage Syntax (使用语法):
#   1. 指定自定义显示文字 (最常用):
#      aff:denmark-faroe-gasadalur-apartments[Gásadalur Apartments]
#
#   2. 省略方括号内容 (自动回退读取 affiliate.yml 中的 title 字段，若无则显示 key):
#      aff:denmark-faroe-gasadalur-apartments[]
#
#   3. 紧接中文或标点符号时 (若前后无空格，可使用双冒号边界语法):
#      推荐入住aff::denmark-faroe-gasadalur-apartments[这家瀑布酒店]，位置极佳。
#
# Data Structure (_data/affiliate.yml):
#   links:
#     denmark-faroe-gasadalur-apartments:
#       title: "Gásadalur Apartments @ World famous waterfall" # 可选，默认锚文本
#       url: "https://dpbolvw.net..."             # 必填，联盟追踪链接
#
# Rendered HTML Output:
#   <a href="..." rel="sponsored noopener" target="_blank">Gásadalur Apartments</a>
# ==============================================================================

Asciidoctor::Extensions.register do
  inline_macro do
    named :aff
    name_positional_attributes 'text'

    process do |_parent, target, attrs|
      # 从 Jekyll 全局内存对象安全读取 _data/affiliate.yml
      site = Jekyll.sites.first
      link_info = site&.data&.dig('affiliate', 'links', target)

      if link_info && link_info['url']
        url = link_info['url']
        # 优先使用宏方括号内的 text，其次使用 yml 中的 title，最后回退为 target key
        anchor_text = attrs['text'] && !attrs['text'].empty? ? attrs['text'] : (link_info['title'] || target)

        %(<a href="#{url}" rel="sponsored noopener" target="_blank">#{anchor_text}</a>)
      else
        # 找不到对应 key 时在构建终端打印黄色警告，并在页面标红提示以防死链发布
        Jekyll.logger.warn 'Affiliate Macro:', "未找到 key 为 '#{target}' 的链接数据"
        %(<span style="color:red;">[Missing Link: #{target}]</span>)
      end
    end
  end
end
