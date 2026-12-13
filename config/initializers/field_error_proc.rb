# Rails wraps a field with errors in a <div class="field_with_errors">, which
# breaks the form layout. Mark the field itself as invalid instead: assistive
# technologies announce it, and the stylesheet shakes and colours it.
ActionView::Base.field_error_proc = proc do |html_tag, _instance|
  html_tag.to_s.sub(/\A<(input|textarea|select)\b/, '<\1 aria-invalid="true"').html_safe
end
