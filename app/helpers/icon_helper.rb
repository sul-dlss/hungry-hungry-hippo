# frozen_string_literal: true

# H3-specific icons; the shared ones (and `icon`) come from SdrViewComponents::Helpers::IconHelper.
module IconHelper
  extend ActionView::Helpers::TagHelper

  def magic_icon(**)
    icon(icon_classes: 'bi bi-stars magic-blue', **)
  end

  def github_icon(**)
    icon(icon_classes: 'bi bi-github', **)
  end

  def open_access_icon(classes: [], **)
    image_tag('open_access_logo.png', alt: 'Open Access icon',
                                      width: 12,
                                      height: 18,
                                      class: ComponentSupport::CssClasses.merge(classes),
                                      **)
  end

  def orcid_icon(classes: [], **)
    content_tag(:img, nil, alt: 'ORCiD icon',
                           src: 'https://info.orcid.org/wp-content/uploads/2019/11/orcid_16x16.png',
                           width: 16,
                           height: 16,
                           classes: ComponentSupport::CssClasses.merge(classes),
                           **)
  end
end
