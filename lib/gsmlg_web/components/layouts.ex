defmodule GsmlgWeb.Layouts do
  use GsmlgWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  slot :hero, required: true
  slot :inner_block, required: true

  def home(assigns) do
    assigns = assign(assigns, :navigation, navigation())

    ~H"""
    <a href="#main-content" class="design-skip-link">Skip to content</a>
    <div class="design-shell design-shell-home">
      <main id="main-content" tabindex="-1">
        <.dm_page_header
          id="home-page-header"
          nav_id="home-page-navigation"
          nav_label="Main navigation"
          class="design-home-header"
          nav_class="design-home-floating-nav"
        >
          <:menu
            :for={{id, label, path} <- @navigation}
            to={path}
            active={id == "overview"}
          >
            {label}
          </:menu>
          <:user_profile class="design-home-tools">
            <a href="https://github.com/gsmlg/phoenix-template" class="design-home-source">Source ↗</a>
            <.dm_theme_switcher />
          </:user_profile>
          {render_slot(@hero)}
        </.dm_page_header>
        {render_slot(@inner_block)}
      </main>
      <footer class="design-footer">
        <span>DuskMoon design reference <span aria-hidden="true">/</span> Built with Phoenix</span>
        <.link navigate={~p"/guidelines"} class="design-text-link">Shared rules. Intentional interfaces.</.link>
      </footer>
    </div>
    <.dm_flash_group flash={@flash} />
    """
  end

  attr :flash, :map, required: true
  attr :active, :string, default: "overview"
  attr :page, :string, default: nil
  attr :subpage, :map, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    breadcrumb = breadcrumb_trail(assigns.active, assigns.page || assigns.active)

    assigns =
      assigns
      |> assign(:navigation, navigation())
      |> assign(:section_links, section_links(assigns.active))
      |> assign(:breadcrumb, breadcrumb)
      |> assign(:current_crumb, assigns.subpage || breadcrumb)

    ~H"""
    <a href="#main-content" class="design-skip-link">Skip to content</a>
    <div class="design-shell">
      <.dm_appbar
        id="design-appbar"
        title="DuskMoon"
        title_to={~p"/"}
        class="appbar-primary design-appbar"
      >
        <:logo><span class="design-mark" aria-hidden="true">d.</span></:logo>
        <:menu
          :for={{id, label, path} <- @navigation}
          to={path}
          active={@active == id}
          class={@active == id && "bg-primary-container text-on-primary-container"}
        >
          {label}
        </:menu>
        <:user_profile>
          <a href="https://github.com/gsmlg/phoenix-template" class="appbar-action design-source-link">Source ↗</a>
        </:user_profile>
      </.dm_appbar>
      <div class="design-body">
        <.dm_left_menu
          :if={@active != "overview"}
          id="design-left-menu"
          class="design-left-menu"
          nav_label={section_title(@active) <> " navigation"}
          collapsible
          storage_key="gsmlg.navigation.collapsed"
        >
          <:title>{section_title(@active)}</:title>
          <:menu :for={{id, label, path, icon} <- @section_links}>
            <.dm_tooltip :let={attrs} id={"design-menu-#{id}"} content={label} position="right">
              <.link
                {attrs}
                navigate={if id != "hologram", do: path}
                href={if id == "hologram", do: path}
                aria-label={label}
                aria-current={if((@page || @active) == id, do: "page")}
                class={(@page || @active) == id && "nested-menu-active"}
              >
                <.dm_mdi name={icon} class="size-5 shrink-0" />
                <span data-left-menu-label>{label}</span>
              </.link>
            </.dm_tooltip>
          </:menu>
        </.dm_left_menu>
        <div class="design-workspace">
          <div :if={@breadcrumb} class="design-topbar">
            <.dm_breadcrumb class="design-breadcrumb">
              <:crumb :for={{label, path} <- @breadcrumb.parents}>
                <%= if path == @current_crumb.path do %>
                  {label}
                <% else %>
                  <.link navigate={path}>{label}</.link>
                <% end %>
              </:crumb>
              <:crumb :if={@subpage}>
                <%= if @breadcrumb.path == @current_crumb.path do %>
                  {@breadcrumb.label}
                <% else %>
                  <.link patch={@breadcrumb.path}>{@breadcrumb.label}</.link>
                <% end %>
              </:crumb>
              <:crumb>{@current_crumb.label}</:crumb>
            </.dm_breadcrumb>
          </div>
          <main id="main-content" tabindex="-1">{render_slot(@inner_block)}</main>
          <footer class="design-footer">
            <span>DuskMoon design reference <span aria-hidden="true">/</span> Built with Phoenix</span>
            <.link navigate={~p"/guidelines"} class="design-text-link">Shared rules. Intentional interfaces.</.link>
          </footer>
        </div>
      </div>
    </div>
    <.dm_flash_group flash={@flash} />
    """
  end

  defp navigation do
    [
      {"overview", "Overview", ~p"/"},
      {"guidelines", "Guidelines", ~p"/guidelines"},
      {"components", "Components", ~p"/components"},
      {"use-cases", "Use Cases", ~p"/use-cases"}
    ]
  end

  @doc false
  def section_links("guidelines") do
    [
      {"guidelines", "Introduction", ~p"/guidelines", "information-outline"},
      {"tokens", "Semantic colors", ~p"/guidelines/colors", "palette-outline"},
      {"specification", "Design specification", ~p"/guidelines/specification",
       "file-document-outline"}
    ]
  end

  def section_links("components") do
    [
      {"components", "Introduction", ~p"/components", "information-outline"},
      {"core", "Core CSS", ~p"/components/core", "palette-outline"},
      {"elements", "Web Components", ~p"/components/elements", "widgets-outline"},
      {"phoenix", "Phoenix", ~p"/components/phoenix", "fire"},
      {"react", "React", ~p"/components/react", "react"}
    ]
  end

  def section_links("use-cases") do
    [
      {"use-cases", "Introduction", ~p"/use-cases", "information-outline"},
      {"settings", "Workspace settings", ~p"/use-cases/workspace-settings", "cog-outline"},
      {"settings-page", "Settings layout", ~p"/use-cases/settings", "cog"},
      {"records", "Record browser", ~p"/use-cases/records", "table"},
      {"confirmation", "Confirmation", ~p"/use-cases/confirmation", "shield-check-outline"},
      {"progress", "Progress", ~p"/use-cases/progress", "progress-check"},
      {"async-data", "Async data loading", ~p"/use-cases/async-data", "database-outline"},
      {"react-chat", "React Chat", ~p"/use-cases/react-chat", "chat-outline"},
      {"react-form", "React Form", ~p"/use-cases/react-form", "clipboard-text-outline"},
      {"session", "Session state", ~p"/use-cases/session", "account-group-outline"},
      {"hologram", "Browser-local state", ~p"/hologram-demo", "web"}
    ]
  end

  def section_links(_), do: []

  @doc false
  def breadcrumb_trail(active, page) do
    with {_, section_label, section_path} <- List.keyfind(navigation(), active, 0),
         {_, page_label, page_path, _icon} <- List.keyfind(section_links(active), page, 0) do
      %{
        parents: [{"Design reference", ~p"/"}, {section_label, section_path}],
        label: page_label,
        path: page_path
      }
    end
  end

  defp section_title(active) do
    Enum.find_value(navigation(), "Overview", fn {id, title, _} ->
      if id == active, do: title
    end)
  end
end
