class ContactMailer < ApplicationMailer
  def inquiry_email(params)
    @company = params[:company]
    @name = params[:name]
    @email = params[:email]
    @phone = params[:phone]
    @country = params[:country]
    @inquiry_type = params[:inquiry_type]
    @product_interest = params[:product_interest]
    @message = params[:message]

    mail(
      to: "sales@jasonbourmount.com",
      reply_to: @email,
      subject: "[Jason Bourmount] New Inquiry from #{@name}"
    )
  end
end
