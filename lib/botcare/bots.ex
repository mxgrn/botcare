defmodule Botcare.Bots do
  @moduledoc """
  The Bots context.
  """

  import Ecto.Query, warn: false
  alias Botcare.Repo
  alias Botcare.TelegramClient

  alias Botcare.Bots.Bot

  @doc """
  Returns the list of bots.

  ## Examples

      iex> list_bots()
      [%Bot{}, ...]

  """
  def list_bots do
    from(b in Bot, order_by: [desc: b.inserted_at])
    |> Repo.all()
  end

  @doc """
  Gets a single bot by ID.

  Returns `nil` if the Bot does not exist.

  ## Examples

      iex> get_bot(123)
      %Bot{}

      iex> get_bot(456)
      nil

  """
  def get_bot(id) do
    Repo.get(Bot, id)
  end

  @doc """
  Gets a single bot.

  Raises `Ecto.NoResultsError` if the Bot does not exist.

  ## Examples

      iex> get_bot!(123)
      %Bot{}

      iex> get_bot!(456)
      ** (Ecto.NoResultsError)

  """
  def get_bot!(id), do: Repo.get!(Bot, id)

  @doc """
  Creates a bot.

  ## Examples

      iex> create_bot(%{field: value})
      {:ok, %Bot{}}

      iex> create_bot(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_bot(attrs \\ %{}) do
    %Bot{}
    |> Bot.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a bot.

  ## Examples

      iex> update_bot(bot, %{field: new_value})
      {:ok, %Bot{}}

      iex> update_bot(bot, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_bot(%Bot{} = bot, attrs) do
    bot
    |> Bot.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Toggles a bot's active status and updates the Telegram webhook URL.

  Returns `{:ok, bot}` if successful, `{:error, reason}` otherwise.

  ## Examples

      iex> toggle_webhook(bot, "https://example.com/maintenance")
      {:ok, %Bot{active: false}}

  """
  def toggle_webhook(%Bot{} = bot, maintenance_url) do
    new_webhook_url =
      case bot do
        %{active: true} -> maintenance_url
        %{active: false} -> bot.endpoint
      end

    case TelegramClient.set_webhook(bot, new_webhook_url) do
      :ok ->
        updated_bot = toggle!(bot)
        {:ok, updated_bot}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp toggle!(%Bot{} = bot) do
    bot
    |> Bot.changeset(%{active: !bot.active})
    |> Repo.update!()
  end

  @doc """
  Deletes a bot.

  ## Examples

      iex> delete_bot(bot)
      {:ok, %Bot{}}

      iex> delete_bot(bot)
      {:error, %Ecto.Changeset{}}

  """
  def delete_bot(%Bot{} = bot) do
    Repo.delete(bot)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking bot changes.

  ## Examples

      iex> change_bot(bot)
      %Ecto.Changeset{data: %Bot{}}

  """
  def change_bot(%Bot{} = bot, attrs \\ %{}) do
    Bot.changeset(bot, attrs)
  end
end
