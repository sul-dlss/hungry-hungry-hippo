# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FormSerializer do
  # Through ActiveJob and JSON, as when a job is enqueued and performed.
  def roundtrip(form)
    serialized = JSON.parse(ActiveJob::Arguments.serialize([form]).to_json)
    ActiveJob::Arguments.deserialize(serialized).first
  end

  describe '.serialize?' do
    it 'serializes ApplicationForms' do
      expect(described_class.serialize?(WorkForm.new)).to be true
      expect(described_class.serialize?(Admin::WorkReportForm.new)).to be true
    end

    it 'does not serialize other objects' do
      expect(described_class.serialize?(Object.new)).to be false
    end
  end

  context 'with a work form, including nested forms' do
    let(:work_form) do
      WorkForm.new(title: title_fixture,
                   druid: 'druid:bc123df4567',
                   abstract: abstract_fixture,
                   contributors_attributes: contributors_fixture,
                   publication_date_attributes: publication_date_fixture,
                   keywords_attributes: keywords_fixture,
                   release_option: 'delay',
                   release_date: release_date_fixture.to_date)
    end

    it 'deserializes the same form class and attributes' do
      deserialized = roundtrip(work_form)

      expect(deserialized).to be_an_instance_of(WorkForm)
      expect(deserialized).to equal_form(work_form)
    end
  end

  context 'with a work form subclass' do
    let(:work_form) { ArticleWorkForm.new(title: title_fixture) }

    it 'deserializes the subclass' do
      expect(roundtrip(work_form)).to be_an_instance_of(ArticleWorkForm)
    end
  end

  context 'with a collection form' do
    let(:collection_form) do
      CollectionForm.new(title: collection_title_fixture,
                         managers_attributes: [{ sunetid: 'jstanford', name: 'Jane Stanford' }])
    end

    it 'deserializes the same form class and attributes' do
      deserialized = roundtrip(collection_form)

      expect(deserialized).to be_an_instance_of(CollectionForm)
      expect(deserialized).to equal_form(collection_form)
    end
  end
end
