defmodule Botcare.Bots.Bot do
  use Ecto.Schema
  import Ecto.Changeset

  schema "bots" do
    field :username, :string
    field :endpoint, :string
    field :token, Botcare.Encrypted.Binary
    field :active, :boolean, default: true
    field :maintenance_message, :string

    timestamps()
  end

  @doc false
  def changeset(bot, attrs) do
    bot
    |> cast(attrs, [:username, :endpoint, :token, :active, :maintenance_message])
    |> validate_required([:username, :endpoint, :token, :active])
    |> validate_username()
    |> validate_endpoint()
    |> validate_token()
  end

  defp validate_username(changeset) do
    changeset
    |> validate_length(:username, min: 5, max: 32)
    |> validate_format(:username, ~r/^[a-zA-Z0-9_]+$/,
      message: "must contain only letters, numbers, and underscores"
    )
  end

  defp validate_endpoint(changeset) do
    changeset
    |> validate_format(:endpoint, ~r/^https:\/\/.+/,
      message: "must be a valid HTTPS URL"
    )
  end

  defp validate_token(changeset) do
    changeset
    |> validate_length(:token, min: 30)
  end
end
