class ContactsController < ApplicationController
  def new; end

  def create
    # Honeypot spam check — bots fill this hidden field, real users don't
    if params[:website].present?
      redirect_to thank_you_contact_path
      return
    end

    unless params[:privacy_consent].present?
      flash.now[:error] = t("contact.form.privacy_required")
      render :new, status: :unprocessable_entity
      return
    end

    if params[:name].present? && params[:email].present? && params[:message].present?
      begin
        send_inquiry_via_sendgrid(contact_params)
        redirect_to thank_you_contact_path
      rescue => e
        Rails.logger.error "Contact email failed: #{e.class} - #{e.message}"
        Rails.logger.error e.backtrace.first(5).join("\n")
        flash.now[:error] = "Failed to send your message. Please try again or email us directly at sales@jasonbourmount.com."
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:error] = t("contact.form.error")
      render :new, status: :unprocessable_entity
    end
  end

  def thank_you; end

  private

  def contact_params
    params.permit(:company, :name, :email, :phone, :country, :inquiry_type, :product_interest, :message)
  end

  def send_inquiry_via_sendgrid(p)
    api_key = Rails.application.credentials.dig(:sendgrid, :api_key)
    from_email = Rails.application.credentials.dig(:sendgrid, :from_email) || "noreply@jasonbourmount.com"

    # Build email body
    details = []
    details << "<strong>Name:</strong> #{ERB::Util.html_escape(p[:name])}"
    details << "<strong>Email:</strong> #{ERB::Util.html_escape(p[:email])}"
    details << "<strong>Company:</strong> #{ERB::Util.html_escape(p[:company])}" if p[:company].present?
    details << "<strong>Phone:</strong> #{ERB::Util.html_escape(p[:phone])}" if p[:phone].present?
    details << "<strong>Country:</strong> #{ERB::Util.html_escape(p[:country])}" if p[:country].present?
    details << "<strong>Inquiry Type:</strong> #{ERB::Util.html_escape(p[:inquiry_type])}" if p[:inquiry_type].present?
    details << "<strong>Product Interest:</strong> #{ERB::Util.html_escape(p[:product_interest])}" if p[:product_interest].present?

    html_body = <<~HTML
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <div style="background-color: #0F2440; padding: 24px 32px; border-radius: 8px 8px 0 0;">
          <h1 style="color: #ffffff; font-size: 20px; margin: 0;">Jason Bourmount</h1>
          <p style="color: rgba(255,255,255,0.6); font-size: 13px; margin: 4px 0 0;">New Contact Inquiry</p>
        </div>
        <div style="padding: 32px; background: #ffffff; border: 1px solid #f0f0f0;">
          <h2 style="color: #0F2440; font-size: 18px; margin: 0 0 20px;">Inquiry Details</h2>
          #{details.map { |d| "<p style='margin: 8px 0; font-size: 14px; color: #333;'>#{d}</p>" }.join}
          <hr style="border: none; border-top: 1px solid #f0f0f0; margin: 20px 0;">
          <h3 style="color: #0F2440; font-size: 15px; margin: 0 0 12px;">Message</h3>
          <div style="background-color: #f8f9fa; border-radius: 6px; padding: 16px; color: #333; font-size: 14px; line-height: 1.6; white-space: pre-wrap;">#{ERB::Util.html_escape(p[:message])}</div>
          <p style="margin-top: 20px; font-size: 13px; color: #888;">Reply to this email to respond to <strong>#{ERB::Util.html_escape(p[:name])}</strong>.</p>
        </div>
        <div style="background-color: #f8f9fa; padding: 16px 32px; border-radius: 0 0 8px 8px; border: 1px solid #f0f0f0; border-top: none;">
          <p style="color: #aaa; font-size: 12px; margin: 0; text-align: center;">Sent from the contact form at jasonbourmount.com</p>
        </div>
      </div>
    HTML

    plain_body = "New Inquiry from #{p[:name]}\n\n#{details.map { |d| ActionController::Base.helpers.strip_tags(d) }.join("\n")}\n\nMessage:\n#{p[:message]}"

    mail = SendGrid::Mail.new
    mail.from = SendGrid::Email.new(email: from_email, name: "Jason Bourmount Website")
    mail.subject = "[Jason Bourmount] New Inquiry from #{p[:name]}"

    personalization = SendGrid::Personalization.new
    personalization.add_to(SendGrid::Email.new(email: "sales@jasonbourmount.com"))
    mail.add_personalization(personalization)

    mail.reply_to = SendGrid::Email.new(email: p[:email], name: p[:name])
    mail.add_content(SendGrid::Content.new(type: "text/plain", value: plain_body))
    mail.add_content(SendGrid::Content.new(type: "text/html", value: html_body))

    sg = SendGrid::API.new(api_key: api_key)
    response = sg.client.mail._("send").post(request_body: mail.to_json)

    Rails.logger.info "SendGrid response: #{response.status_code}"
    unless response.status_code.to_i.between?(200, 299)
      raise "SendGrid API error: #{response.status_code} - #{response.body}"
    end
  end
end
