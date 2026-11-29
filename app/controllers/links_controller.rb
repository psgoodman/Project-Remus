class LinksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_link
  before_action :require_gm

  def update
    system = @link.destination_system
    galaxy = system.galaxy

    # Lanes are stored as a pair of rows; find the opposite direction.
    reverse = Link.find_by(
      origin_system_id: @link.destination_system_id,
      destination_system_id: @link.origin_system_id
    )
    new_length = params.require(:link).permit(:length)[:length]

    begin
      Link.transaction do
        @link.update!(length: new_length)
        reverse&.update!(length: new_length)
      end
      flash[:notice] = "Lane length updated."
    rescue ActiveRecord::RecordInvalid => e
      flash[:alert] = "Couldn't update lane: #{e.record.errors.full_messages.to_sentence}"
    end

    redirect_to galaxy_system_path(galaxy, system)
  end

  private

  def set_link
    @link = Link.find(params[:id])
  end

  def require_gm
    require_gm!(@link.destination_system.galaxy, "Only the GM can change lane lengths.")
  end
end