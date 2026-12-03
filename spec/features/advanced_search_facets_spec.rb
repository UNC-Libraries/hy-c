# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec/support/full_text.rb')

RSpec.describe 'Advanced search facets', type: :feature do
  let(:solr) { Blacklight.default_index.connection }
  let(:id_prefix) { "advanced-facet-test-#{SecureRandom.hex(8)}" }
  let(:ids) { (1..55).map { |number| "#{id_prefix}-#{number}" } }
  let(:facet) { '.blacklight-edition_sim' }

  before do
    solr.add(ids.each_with_index.map do |id, index|
      FULL_TEXT_WORK.merge(
        id: id,
        title_tesim: ["Facet test work #{index + 1}"],
        edition_sim: ["Facet edition #{format('%02d', index + 1)}"]
      )
    end)
    solr.commit
  end

  after do
    solr.delete_by_id(ids)
    solr.commit
  end

  it 'pages and retains selections without JavaScript' do
    visit '/catalog/advanced'
    fill_in 'All Fields', with: 'Facet test'
    expect(page).to have_css("#{facet} input[type=checkbox]", maximum: 5, visible: :all)
    click_button 'Browse Version results'
    check 'Facet edition 01'
    click_button 'Next'
    check 'Facet edition 25'
    click_button 'Previous'
    expect(page).to have_checked_field('Facet edition 01')
    click_button 'Apply selections'
    expect(find_field('All Fields').value).to eq('Facet test')
    expect(page).to have_checked_field('Facet edition 01', visible: :all)
    expect(page).to have_checked_field('Facet edition 25', visible: :all)
    click_button 'Search'
    expect(page).to have_content('Facet test work 1')
    expect(page).to have_content('Facet test work 25')
    expect(page).not_to have_content(/Facet test work 2\b/)
  end

  it 'keeps selections across modal pages and allows removing them', js: true do
    visit '/catalog/advanced'
    expect(page).to have_css('#advanced-search-submit')
    find("#{facet} .collapse-toggle").click
    find("#{facet} .advanced-facet-picker", text: 'Browse Version results').click
    within '#blacklight-modal' do
      check 'Facet edition 01'
      click_button 'Next'
      check 'Facet edition 25'
      click_button 'Previous'
      expect(page).to have_checked_field('Facet edition 01')
      find('button.advanced-facet-apply').click
    end
    expect(page).to have_css('#advanced-search-submit')
    find("#{facet} .advanced-facet-picker", text: 'Browse Version results').click
    within '#blacklight-modal' do
      uncheck 'Facet edition 01'
      click_button 'Next'
      expect(page).to have_checked_field('Facet edition 25')
      find('button.advanced-facet-apply').click
    end
    expect(page).to have_checked_field('Facet edition 25', visible: :all)
    expect(page).to have_unchecked_field('Facet edition 01', visible: :all)
    page.execute_script("document.getElementById('advanced-search-submit').click();")
    expect(page).to have_content('Facet test work 25')
    expect(page).not_to have_content(/Facet test work 1\b/)
  end

end
