defmodule PostAnalytics do
  @moduledoc """Post Analytics event and feature flag client."""
  @version "0.1.0"

  defstruct [:api_key, :host, timeout: 10_000]

  def new(api_key \\ System.get_env("POST_PROJECT_API_KEY"), host \\ System.get_env("POST_ANALYTICS_HOST"), opts \\ []) do
    key = if is_binary(api_key), do: String.trim(api_key), else: ""
    base = if is_binary(host), do: String.trim_trailing(String.trim(host), "/"), else: ""
    timeout = Keyword.get(opts, :timeout, 10_000)
    cond do
      key == "" -> {:error, :missing_project_api_key}
      not String.starts_with?(base, ["https://", "http://"]) -> {:error, :invalid_host}
      timeout <= 0 -> {:error, :invalid_timeout}
      true -> {:ok, %__MODULE__{api_key: key, host: base, timeout: timeout}}
    end
  end

  def capture(%__MODULE__{} = client, event, distinct_id, properties \\ %{}) do
    if is_binary(event) and event != "" and is_binary(distinct_id) and distinct_id != "" do
      props = properties |> Map.put("$lib", "post-analytics-elixir") |> Map.put("$lib_version", @version)
      post(client, "/i/v0/e/", %{api_key: client.api_key, event: event, distinct_id: distinct_id, properties: props,
        timestamp: DateTime.utc_now() |> DateTime.to_iso8601()})
    else
      {:error, :event_and_distinct_id_required}
    end
  end

  def identify(%__MODULE__{} = client, user_id, anonymous_id \\ nil, properties \\ %{}) do
    fields = %{"$set" => properties}
    fields = if anonymous_id, do: Map.put(fields, "$anon_distinct_id", anonymous_id), else: fields
    capture(client, "$identify", user_id, fields)
  end

  def load_feature_flags(%__MODULE__{} = client, distinct_id, groups \\ nil) do
    body = %{api_key: client.api_key, distinct_id: distinct_id}
    body = if groups, do: Map.put(body, :groups, groups), else: body
    post(client, "/flags/?v=2", body)
  end

  defp post(client, path, payload) do
    url = String.to_charlist(client.host <> path)
    headers = [{~c"content-type", ~c"application/json"}, {~c"accept", ~c"application/json"}]
    request = {url, headers, ~c"application/json", Jason.encode!(payload)}
    case :httpc.request(:post, request, [timeout: client.timeout, connect_timeout: min(client.timeout, 5000)], [body_format: :binary]) do
      {:ok, {{_, status, _}, _response_headers, body}} when status >= 200 and status < 300 ->
        if body == "", do: {:ok, %{}}, else: Jason.decode(body)
      {:ok, {{_, status, _}, _, body}} -> {:error, {:http_error, status, body}}
      {:error, reason} -> {:error, {:transport_error, reason}}
    end
  end
end
