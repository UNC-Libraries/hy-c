# frozen_string_literal: true

module AdvancedSearch
  class MultiSelectFacetComponent < Blacklight::Component
    def initialize(facet_field:, layout: nil)
      @facet_field = facet_field
      # Use the custom layout for advanced-search facets so the facet values
      # and the browse-values control share the same collapsible container.
      @layout = layout == false ? Blacklight::FacetFieldNoLayoutComponent : AdvancedSearch::FacetLayoutComponent
    end

    # Preserve the facet when selected values are no longer present in the
    # current Solr response, so users can still see and remove those values.
    def render?
      presenters.any? || selected_values.any?
    end

    # Build the standard Blacklight presenters for the values returned by the
    # facet paginator. The presenter contains labels, counts, and facet values
    # used by the view.
    def presenters
      return [] unless @facet_field.paginator
      return to_enum(:presenters) unless block_given?

      @facet_field.paginator.items.each do |item|
        presenter = @facet_field.facet_field.item_presenter || Blacklight::FacetItemPresenter
        yield presenter.new(item, @facet_field.facet_field, helpers, @facet_field.key, @facet_field.search_state)
      end
    end

    # Advanced-search facets submit multiple values through f_inclusive.
    def selected_values
      Array(@facet_field.search_state.params.dig(:f_inclusive, @facet_field.key))
    end

    # Keep selected values visible even when pagination or the current query
    # prevents Solr from returning them among the facet results.
    def extra_values
      selected_values - presenters.map(&:value)
    end
  end
end
