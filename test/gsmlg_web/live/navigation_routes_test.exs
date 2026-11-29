defmodule GsmlgWeb.NavigationRoutesTest do
  use GsmlgWeb.ConnCase
  import Phoenix.LiveViewTest

  test "every sidebar destination is a distinct path without fragments or query selectors" do
    for section <- ~w(guidelines components use-cases) do
      paths = Enum.map(GsmlgWeb.Layouts.section_links(section), &elem(&1, 2))
      assert length(paths) == length(Enum.uniq(paths))

      for path <- paths do
        uri = URI.parse(path)
        assert is_nil(uri.fragment), "Sidebar destination must be a route: #{path}"
        assert is_nil(uri.query), "Sidebar destination must be a route: #{path}"
      end
    end
  end

  test "breadcrumbs include the active sidebar entry and link to parent routes", %{conn: conn} do
    breadcrumb = "nav[aria-label='Breadcrumb'] ol"

    for {path, section, section_path, current} <- [
          {~p"/use-cases", "Use Cases", ~p"/use-cases", "Introduction"},
          {~p"/use-cases/records", "Use Cases", ~p"/use-cases", "Record browser"},
          {~p"/components/core", "Components", ~p"/components", "Core CSS"}
        ] do
      {:ok, view, _} = live(conn, path)
      assert has_element?(view, "#{breadcrumb} li:first-child a[href='/']", "Design reference")
      assert has_element?(view, "#{breadcrumb} li:nth-child(2)", section)

      assert has_element?(
               view,
               "#{breadcrumb} li:nth-child(3) span[aria-current='page']",
               current
             )

      refute has_element?(view, "#{breadcrumb} a[aria-current='page']")

      if path == section_path do
        refute has_element?(view, "#{breadcrumb} a[href='#{section_path}']")
      else
        assert has_element?(
                 view,
                 "#{breadcrumb} li:nth-child(2) a[href='#{section_path}']",
                 section
               )
      end
    end
  end

  test "component routes render only their selected integration and highlight it", %{conn: conn} do
    for topic <- ~w(core elements phoenix react) do
      path = "/components/#{topic}"
      {:ok, view, _} = live(conn, path)
      assert has_element?(view, "section##{topic}")
      assert has_element?(view, "#design-left-menu a[href='#{path}'][aria-current='page']")

      for other <- ~w(core elements phoenix react) -- [topic] do
        refute has_element?(view, "section##{other}")
      end
    end
  end

  test "guideline topics have separate directly accessible content", %{conn: conn} do
    for {path, present, absent} <- [
          {"/guidelines/colors", "#token-examples", "#design-specification"},
          {"/guidelines/specification", "#design-specification", "#token-examples"}
        ] do
      {:ok, view, _} = live(conn, path)
      assert has_element?(view, present)
      refute has_element?(view, absent)
      assert has_element?(view, "#design-left-menu a[href='#{path}'][aria-current='page']")
    end
  end

  test "workflow routes render only their selected example", %{conn: conn} do
    topics = [
      {"workspace-settings", "workspace-settings"},
      {"records", "record-browser"},
      {"confirmation", "confirmation"},
      {"progress", "progress"},
      {"react-chat", "react-chat"},
      {"react-form", "react-form"}
    ]

    for {topic, id} <- topics do
      path = "/use-cases/#{topic}"
      {:ok, view, _} = live(conn, path)
      assert has_element?(view, "section##{id}")
      assert has_element?(view, "#design-left-menu a[href='#{path}'][aria-current='page']")

      for {_other_topic, other_id} <- topics -- [{topic, id}] do
        refute has_element?(view, "section##{other_id}")
      end

      refute has_element?(view, "#lifetime-title")
    end
  end
end
