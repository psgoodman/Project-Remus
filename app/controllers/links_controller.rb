class LinksController < ApplicationController
  before_action :authenticate_user!

  def update
    link = Link.find(params[:id])
    system = link.destination_system
    galaxy = system.galaxy

    unless current_user == galaxy.gm || current_user.authority == "admin"
      redirect_to galaxy_system_path(galaxy, system),
        alert: "Only the GM can change lane lengths."
      return
    end

    # Lanes are stored as a pair of rows; find the opposite direction.
    reverse = Link.find_by(
      origin_system_id: link.destination_system_id,
      destination_system_id: link.origin_system_id
    )
    new_length = params.require(:link).permit(:length)[:length]

    begin
      Link.transaction do
        link.update!(length: new_length)
        reverse&.update!(length: new_length)
      end
      flash[:notice] = "Lane length updated."
    rescue ActiveRecord::RecordInvalid => e
      flash[:alert] = "Couldn't update lane: #{e.record.errors.full_messages.to_sentence}"
    end

    redirect_to galaxy_system_path(galaxy, system)
  end
end