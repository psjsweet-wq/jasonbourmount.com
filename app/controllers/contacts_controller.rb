class ContactsController < ApplicationController
  def new; end

  def create
    if params[:name].present? && params[:email].present? && params[:message].present?
      begin
        ContactMailer.inquiry_email(contact_params).deliver_now
        redirect_to thank_you_contact_path(locale: I18n.locale)
      rescue => e
        Rails.logger.error "Contact email failed: #{e.message}"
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
end
