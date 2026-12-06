class ImportsController < ApplicationController
  before_action :require_admin!

  def new
  end

  def create
    file = params[:file]
    import_type = params[:import_type].to_sym

    unless file
      redirect_to new_import_path, alert: t("imports.please_select_file")
      return
    end

    unless %i[customers employees products].include?(import_type)
      redirect_to new_import_path, alert: t("imports.invalid_type")
      return
    end

    # Roo determines the parser by file extension. Copy to a temp file with a
    # recognised extension (.csv / .xlsx / .xls) so odd extensions such as
    # .cvs still work.
    ext = File.extname(file.original_filename).downcase
    unless %w[.csv .xlsx .xls].include?(ext)
      ext = ".csv"
    end

    temp_file = Tempfile.new([file.original_filename.parameterize, ext])
    temp_file.binmode
    temp_file.write(file.read)
    temp_file.rewind

    service = ImportService.new(file_path: temp_file.path, import_type: import_type)
    results = service.call

    temp_file.close
    temp_file.unlink

    if results[:errors].any?
      flash[:alert] = build_flash_message(results)
    else
      flash[:notice] = build_flash_message(results)
    end

    redirect_to case import_type
                when :customers then customers_path
                when :employees then employees_path
                when :products then products_path
                end
  end

  private

  def build_flash_message(results)
    parts = []
    parts << "#{results[:created]} imported" if results[:created].positive?
    parts << "#{results[:skipped]} skipped" if results[:skipped].positive?
    parts << "#{results[:errors].size} error(s)" if results[:errors].any?

    message = parts.join(", ")
    message += ". #{results[:errors].first(3).join("; ")}" if results[:errors].any?
    message
  end
end
