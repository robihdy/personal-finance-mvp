module ApplicationHelper
  include Pagy::Frontend

  def nav_link_to(label, path, icon: nil)
    active = current_page?(path)
    link_to path,
            class: "flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors " \
                   "#{active ? 'bg-brand-100 text-brand-700 font-medium' : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'}" do
      concat(tag.span(icon, class: "w-5 h-5 text-current opacity-70")) if icon
      concat(tag.span(label))
    end
  end
end
