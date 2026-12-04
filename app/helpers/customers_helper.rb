module CustomersHelper
  def customer_photo_tag(customer, **options)
    return unless customer.id_photo.attached?

    image_tag rails_blob_path(customer.id_photo, only_path: true),
              alt: customer.full_name,
              loading: "lazy",
              **options
  end

  def customer_status_badge(customer)
    if customer.active?
      content_tag(:span, "Active", class: "badge badge-success")
    else
      content_tag(:span, "Inactive", class: "badge badge-neutral")
    end
  end
end
