defmodule Botcare.TelegramClient do
  @moduledoc """
  Client for interacting with the Telegram Bot API.
  """
  use Tesla
  require Logger

  plug Tesla.Middleware.BaseUrl, "https://api.telegram.org"
  plug Tesla.Middleware.JSON

  @doc """
  Sets the webhook URL for a bot.
  """
  def set_webhook(bot, url) do
    webhook_secret = Application.get_env(:botcare, :telegram)[:webhook_secret]

    "/bot#{bot.token}/setWebhook"
    |> post(%{url: url, secret_token: webhook_secret})
    |> parse_response("set_webhook")
  end

  @doc """
  Sends a text message to a chat.
  """
  def send_message(bot, chat_id, message) do
    "/bot#{bot.token}/sendMessage"
    |> post(%{chat_id: chat_id, text: message})
    |> parse_response("send_message")
  end

  # Parse successful response
  defp parse_response({:ok, %Tesla.Env{body: %{"ok" => true}}}, _action) do
    :ok
  end

  # Parse Telegram API error response
  defp parse_response({:ok, %Tesla.Env{body: %{"ok" => false, "description" => description}}}, action) do
    Logger.error("Telegram API #{action} failed: #{description}")
    {:error, description}
  end

  # Parse network/HTTP errors
  defp parse_response({:error, reason}, action) do
    Logger.error("Telegram API #{action} network error: #{inspect(reason)}")
    {:error, "Network error: #{inspect(reason)}"}
  end

  # Parse unexpected responses
  defp parse_response(response, action) do
    Logger.error("Telegram API #{action} unexpected response: #{inspect(response)}")
    {:error, "Unexpected API response"}
  end
end
