# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Create an article deposit' do
  let(:druid) { druid_fixture }
  let(:user) { create(:user, agreed_to_terms_at: nil) }

  let(:doi) { '10.1128/mbio.01735-25' }
  let(:not_found_doi) { '10.1234/doesnotexistoncrossref' }

  before do
    create(:collection, user:, title: collection_title_fixture, druid: collection_druid_fixture, depositors: [user],
                        article_deposit_enabled: true, license: 'https://opensource.org/licenses/BSD-3-Clause',
                        license_option: 'required')

    allow(CrossrefService).to receive(:call).with(doi: not_found_doi).and_raise(CrossrefService::NotFound)
    allow(CrossrefService).to receive(:call).with(doi:)
                                            .and_return({ title: title_fixture,
                                                          contributors_attributes: [{ first_name: 'A.',
                                                                                      last_name: 'User' }],
                                                          related_works_attributes:
                                                                     [{ identifier: "https://doi.org/#{doi}" }] })

    # Stubbing out for Deposit Job
    allow(Sdr::Repository).to receive(:register) do |args|
      cocina_params = args[:cocina_object].to_h
      cocina_params[:externalIdentifier] = druid
      cocina_params[:description][:purl] = Sdr::Purl.from_druid(druid:)
      cocina_params[:description][:note] << { type: 'version identification', value: 'Author accepted version' }
      cocina_params[:structural] = { isMemberOf: [collection_druid_fixture] }
      cocina_params[:administrative] = { hasAdminPolicy: Settings.apo }
      cocina_object = Cocina::Models.build(cocina_params)
      @registered_cocina_object = Cocina::Models.with_metadata(cocina_object, 'abc123')
    end
    allow(Sdr::Repository).to receive(:accession)

    # Stubbing out for show page
    allow(Sdr::Repository).to receive(:find).with(druid:).and_invoke(->(_arg) { @registered_cocina_object })
    allow(Sdr::Repository).to receive(:status).with(druid:).and_return(build(:first_accessioning_version_status))
    allow(Sdr::Repository).to receive(:latest_user_version).with(druid:).and_return(1)
    allow(Sdr::Event).to receive(:list).and_return([])

    sign_in(user)
  end

  it 'creates and deposits an article', :dropzone do
    visit dashboard_path
    expect(page).to have_css("a[aria-label='Deposit article by DOI, PMCID to #{collection_title_fixture}']")
    click_link_or_button('Deposit article by DOI, PMCID')

    # Breadcrumb
    expect(page).to have_link('Dashboard', href: dashboard_path)
    expect(page).to have_link(collection_title_fixture, href: collection_path(collection_druid_fixture))
    expect(page).to have_css('.breadcrumb-item', text: 'Article deposit')

    expect(page).to have_css('h1', text: 'Article deposit')
    expect(page).to have_css('h2', text: 'Upload your article')
    expect(page).to have_css('h2 .required', text: '*')
    expect(page).to have_css('h2 .visually-hidden', text: '(required)', visible: :all)

    # Validate blank DOI submission
    click_link_or_button('Get publication info from DOI/PMCID')
    expect(page).to have_css('.invalid-feedback', text: 'A DOI or PMCID is required')
    expect(page).to have_css(
      'input#article_identifier[aria-invalid="true"][aria-describedby="article_identifier_error"]'
    )

    # Validate missing DOI submission
    fill_in 'article_identifier', with: not_found_doi
    click_link_or_button('Get publication info from DOI/PMCID')
    expect(page).to have_css('.invalid-feedback', text: 'Unable to retrieve metadata for this DOI/PMCID')
    expect(Ahoy::Event.where_event(Ahoy::Event::IDENTIFIER_LOOKUP_NOT_FOUND,
                                   identifier: not_found_doi,
                                   identifier_type: 'DOI').count).to eq(1)

    # Deposit without required fields
    fill_in 'article_identifier', with: doi
    click_link_or_button('Deposit')
    expect(page).to have_css('.alert-danger', text: 'Required fields have not been filled out.')
    expect(page).to have_css('.invalid-feedback', text: 'At least one file is required')
    expect(page).to have_css('.invalid-feedback', text: 'Version is required')
    expect(page).to have_css('.invalid-feedback', text: 'Must be accepted')
    expect(page).to have_css('.invalid-feedback',
                             text: 'You must click "Get publication info from DOI/PMCID" before editing or depositing.')
    expect(page).to have_css(
      'select#article_article_version_identification[aria-invalid="true"]' \
      '[aria-describedby="article_article_version_identification_error"]'
    )

    # Lookup
    click_link_or_button('Get publication info from DOI/PMCID')
    expect(page).to have_no_css('.invalid-feedback')
    expect(Ahoy::Event.where_event(Ahoy::Event::IDENTIFIER_LOOKUP_SUCCESS,
                                   identifier: doi,
                                   identifier_type: 'DOI').count).to eq(1)

    within('#article-table') do
      expect(page).to have_css('th', text: 'Title')
      expect(page).to have_css('td', text: title_fixture)
    end

    # Adding a file
    find('.dropzone').drop('spec/fixtures/files/hippo.png')
    expect(page).to have_css('table#content-table td', text: 'hippo.png')
    expect(page).to have_no_css('.invalid-feedback', text: 'At least one file is required')

    # Setting version description
    select('Author accepted version', from: 'Which version are you depositing?')

    # License is selectable and pre-set to the default even though collection setting had a different required license
    expect(page).to have_select('License', selected: 'CC BY 4.0 Attribution International')
    select('CC BY-NC 4.0 Attribution-NonCommercial International', from: 'License')

    # Agreeing to terms
    check('I agree to the Terms of Deposit')

    # Deposit
    click_link_or_button('Deposit')

    # Waiting page may be too fast to catch so not testing.
    # On show page
    expect(page).to have_css('h1', text: title_fixture)
    expect(page).to have_css('.status', text: 'Depositing')
    expect(page).to have_css('.alert-success', text: 'Deposit successfully submitted')
    expect(page).to have_no_link('Edit or deposit')

    # Details
    within('#details-table') do
      expect(page).to have_css('td', text: 'A DOI will not be assigned.')
    end

    # Title
    within('#title-table') do
      expect(page).to have_css('td', text: title_fixture)
    end

    # Work types
    within('#work-type-table') do
      expect(page).to have_css('td', text: 'Text')
      expect(page).to have_css('td', text: 'Article')
      expect(page).to have_css('td', text: 'Author accepted version')
    end

    # Access settings
    within('#access-table') do
      expect(page).to have_css('td', text: 'Immediately')
      expect(page).to have_css('td', text: 'Everyone')
    end

    # License
    within('#license-table') do
      expect(page).to have_css('td', text: 'CC BY-NC 4.0 Attribution-NonCommercial International')
    end

    expect(Sdr::Repository).to have_received(:accession)

    # Ahoy events created
    work = Work.find_by(druid:)
    expect(work).to be_present
    completed_events = Ahoy::Event.where_event(Ahoy::Event::ARTICLE_FORM_COMPLETED, work_id: work.id)
    expect(completed_events.count).to eq(1)
    visit_id = completed_events.first.visit_id
    expect(Ahoy::Event.where_event(Ahoy::Event::ARTICLE_FORM_STARTED).where(visit_id:).count).to eq(1)
    expect(Ahoy::Event.where_event(Ahoy::Event::ARTICLE_CREATED, work_id: work.id, deposit: true).count).to eq(1)
  end

  context 'with a PMID' do
    let(:pmid) { '40833413' }
    let(:doi) { '10.1073/pnas.2513219122' }
    let(:pubmed_article_title) { 'Pubmed Article' }

    before do
      allow(PubmedService).to receive(:call).with(search: pmid).and_return(doi)
      allow(CrossrefService).to receive(:call).with(doi:)
                                              .and_return({ title: pubmed_article_title,
                                                            contributors_attributes: [{ first_name: 'A.',
                                                                                        last_name: 'User' }],
                                                            related_works_attributes:
                                                                           [{ identifier: "https://doi.org/#{doi}" }] })
    end

    it 'creates and deposits an article', :dropzone do
      visit dashboard_path
      click_link_or_button('Deposit article by DOI, PMCID')

      # Breadcrumb
      expect(page).to have_link('Dashboard', href: dashboard_path)
      expect(page).to have_link(collection_title_fixture, href: collection_path(collection_druid_fixture))
      expect(page).to have_css('.breadcrumb-item', text: 'Article deposit')

      expect(page).to have_css('h1', text: 'Article deposit')

      # Look up DOI via PMID
      fill_in 'article_identifier', with: pmid
      click_link_or_button('Get publication info from DOI/PMCID')
      expect(page).to have_no_css('.invalid-feedback')
      expect(Ahoy::Event.where_event(Ahoy::Event::IDENTIFIER_LOOKUP_SUCCESS,
                                     identifier: pmid,
                                     identifier_type: 'PMCID').count).to eq(1)

      within('#article-table') do
        expect(page).to have_css('th', text: 'DOI')
        expect(page).to have_css('td', text: "https://doi.org/#{doi}")
        expect(page).to have_css('th', text: 'Title')
        expect(page).to have_css('td', text: pubmed_article_title)
      end
    end
  end

  context 'with a DOI' do
    let(:doi) { '10.1073/pnas.2513219122' }

    context 'with metadata that indicates it is not a journal article' do
      before do
        allow(CrossrefService).to receive(:call).with(doi:).and_raise(CrossrefService::NotJournalArticle)
      end

      it 'alerts that the DOI is not a journal article', :dropzone do
        visit dashboard_path
        click_link_or_button('Deposit article by DOI, PMCID')

        # Breadcrumb
        expect(page).to have_link('Dashboard', href: dashboard_path)
        expect(page).to have_link(collection_title_fixture, href: collection_path(collection_druid_fixture))
        expect(page).to have_css('.breadcrumb-item', text: 'Article deposit')

        expect(page).to have_css('h1', text: 'Article deposit')

        # Look up DOI via PMID
        fill_in 'article_identifier', with: doi
        click_link_or_button('Get publication info from DOI/PMCID')
        expect(page).to have_css('.invalid-feedback',
                                 text: 'The metadata for this identifier indicates it is not a journal article.')
        expect(Ahoy::Event.where_event(Ahoy::Event::IDENTIFIER_LOOKUP_NOT_ARTICLE,
                                       identifier: doi,
                                       identifier_type: 'DOI').count).to eq(1)
      end
    end

    context 'with metadata that is incomplete' do
      before do
        allow(CrossrefService).to receive(:call).with(doi:).and_return({ title: title_fixture })
      end

      it 'alerts that the DOI is not a journal article', :dropzone do
        visit dashboard_path
        click_link_or_button('Deposit article by DOI, PMCID')

        # Breadcrumb
        expect(page).to have_link('Dashboard', href: dashboard_path)
        expect(page).to have_link(collection_title_fixture, href: collection_path(collection_druid_fixture))
        expect(page).to have_css('.breadcrumb-item', text: 'Article deposit')

        expect(page).to have_css('h1', text: 'Article deposit')

        # Look up DOI via PMID
        fill_in 'article_identifier', with: doi
        click_link_or_button('Get publication info from DOI/PMCID')
        expect(page).to have_css('.invalid-feedback', text: 'The metadata for this identifier is incomplete.')
        expect(Ahoy::Event.where_event(Ahoy::Event::IDENTIFIER_LOOKUP_WITH_INCOMPLETE_METADATA,
                                       identifier: doi,
                                       identifier_type: 'DOI').count).to eq(1)
      end
    end
  end
end
