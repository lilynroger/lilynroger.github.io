# frozen_string_literal: true

require 'asciidoctor'
require 'asciidoctor/extensions'

# ==============================================================================
# Affiliate Disclosure Block Macro for Jekyll + Asciidoctor
#
# Usage Syntax (使用语法 - 需单独占一行，前后留空行):
#   aff_disclosure::[]
#
# Rendered HTML Output:
#   <aside class="affiliate-disclosure" role="note">...</aside>
# ==============================================================================

Asciidoctor::Extensions.register do
  block_macro do
    named :aff_disclosure

    process do |parent, _target, _attrs|
      disclosure_text = '声明：本文包含联盟推广链接。如果您通过这些链接完成预订，我可能会获得少量佣金，且不会增加您的任何额外费用。'
      html = %(<aside class="text-body-secondary fst-italic small affiliate-disclosure mb-3" role="note">#{disclosure_text}</aside>)
      create_pass_block parent, html, {}
    end
  end
end

