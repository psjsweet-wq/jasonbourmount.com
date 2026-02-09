class ContactsController < ApplicationController
  def new; end

  def create
    if params[:email].present? && params[:message].present?
      redirect_to thank_you_contact_path(locale: I18n.locale)
    else
      flash.now[:error] = t("contact.form.error")
      render :new, status: :unprocessable_entity
    end
  end

  def thank_you; end
end
