module Pagination
  extend ActiveSupport::Concern

  private

  def paginate(scope, per_page: 15)
    @per_page = per_page
    @total_count = scope.count
    @total_pages = [ (@total_count.to_f / @per_page).ceil, 1 ].max
    @page = [ [ params[:page].to_i, 1 ].max, @total_pages ].min

    @records = scope
               .limit(@per_page)
               .offset((@page - 1) * @per_page)
  end
end
