# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationForm do
  describe '.model_name' do
    let(:test_form_class) { Class.new(described_class) }

    before do
      stub_const('TestForm', test_form_class)
    end

    it 'returns a model name without the "Form" suffix' do
      expect(TestForm.model_name).to eq('Test')
    end
  end

  describe '.immutable_attributes' do
    let(:test_form_class) { Class.new(described_class) }

    before do
      stub_const('TestForm', test_form_class)
    end

    it 'returns an empty array' do
      expect(TestForm.immutable_attributes).to be_empty
    end
  end

  describe '.user_editable_attributes' do
    let(:test_form_class) do
      Class.new(described_class) do
        attribute :foo, :string
        attribute :bar, array: true
        attribute :baz, :string

        def self.immutable_attributes
          [:baz]
        end
      end
    end

    before do
      stub_const('TestForm', test_form_class)
    end

    it 'returns attributes not declared as immutable' do
      expect(TestForm.send(:user_editable_attributes)).to eq([:foo, { bar: [] }])
    end
  end

  describe '.params_from' do
    let(:test_form_class) do
      Class.new(described_class) do
        attribute :title, :string
        has_many :widgets
      end
    end
    let(:widget_form_class) { Class.new(described_class) { attribute :name, :string } }

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('TestForm', test_form_class)
    end

    def params(hash)
      ActionController::Parameters.new(hash)
    end

    it 'permits indexed nested attributes, as fields_for submits them' do
      form_params = TestForm.params_from(params(test: { title: 'A title', other: 'x',
                                                        widgets_attributes: { '0' => { name: 'One' } } }))

      expect(form_params.to_h).to eq('title' => 'A title', 'widgets_attributes' => { '0' => { 'name' => 'One' } })
    end

    it 'returns empty params when the form params are absent' do
      expect(TestForm.params_from(params({})).to_h).to eq({})
    end

    it 'raises when required form params are absent' do
      expect { TestForm.params_from(params({}), required: true) }
        .to raise_error(ActionController::ParameterMissing)
    end

    it 'raises when the form params are not a hash' do
      [true, false].each do |required|
        expect { TestForm.params_from(params(test: 'invalid'), required:) }
          .to raise_error(ActionController::ParameterMissing)
        expect { TestForm.params_from(params(test: %w[invalid]), required:) }
          .to raise_error(ActionController::ParameterMissing)
      end
    end
  end

  describe '.has_many and .has_one' do
    subject(:form_instance) { TestForm.new }

    let(:test_form_class) do
      Class.new(described_class) do
        has_many :widgets, prepopulate: 2
        has_one :publication_date, prepopulate: true
      end
    end

    let(:widget_form_class) do
      Class.new(described_class) do
        attribute :fake_attr, :string
      end
    end

    let(:publication_date_form_class) do
      Class.new(described_class) do
        attribute :year, :integer
      end
    end

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('PublicationDateForm', publication_date_form_class)
      stub_const('TestForm', test_form_class)
    end

    it 'sets explicit cardinality metadata for has_many' do
      expect(TestForm.associations['widgets'][:type]).to eq(:has_many)
      expect(form_instance.widgets).to be_empty
    end

    it 'supports render options metadata for has_many' do
      expect(TestForm.nested_attributes_options['widgets']).to include(prepopulate: 2)
    end

    it 'sets explicit cardinality metadata for has_one' do
      expect(TestForm.associations['publication_date'][:type]).to eq(:has_one)
      expect(form_instance.publication_date).to be_nil
    end

    it 'supports render options metadata for has_one' do
      expect(TestForm.nested_attributes_options['publication_date']).to include(prepopulate: true)
    end

    it 'hydrates has_one attributes as a single form object' do
      form_instance.publication_date_attributes = { year: 2024 }

      expect(form_instance.publication_date).to be_a(PublicationDateForm)
      expect(form_instance.publication_date.year).to eq(2024)
    end

    it 'prepopulate! builds minimum rows for has_many' do
      form_instance.prepopulate!

      expect(form_instance.widgets.size).to eq(2)
      expect(form_instance.widgets).to all(be_a(WidgetForm))
    end

    it 'prepopulate! builds empty has_one when configured' do
      form_instance.prepopulate!

      expect(form_instance.publication_date).to be_a(PublicationDateForm)
    end
  end

  describe '.nested_attributes_options' do
    let(:test_form_class) do
      Class.new(described_class) do
        has_many :widgets, allow_destroy: true
        has_one :publication_date, reject_if: :all_blank
      end
    end

    let(:widget_form_class) { Class.new(described_class) }
    let(:publication_date_form_class) { Class.new(described_class) }

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('PublicationDateForm', publication_date_form_class)
      stub_const('TestForm', test_form_class)
    end

    it 'stores options keyed by nested association name' do
      expect(TestForm.nested_attributes_options).to match(
        'widgets' => include(allow_destroy: true),
        'publication_date' => include(reject_if: :all_blank)
      )
    end
  end

  describe '.prepopulate!' do
    subject(:form_instance) { TestForm.new }

    let(:test_form_class) do
      Class.new(described_class) do
        has_many :widgets, prepopulate: 1
        has_one :publication_date, prepopulate: true
      end
    end

    let(:widget_form_class) { Class.new(described_class) }
    let(:publication_date_form_class) { Class.new(described_class) }

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('PublicationDateForm', publication_date_form_class)
      stub_const('TestForm', test_form_class)
    end

    it 'prepopulate! returns self' do
      expect(form_instance.prepopulate!).to eq(form_instance)
    end
  end

  describe '.nested_attributes inheritance' do
    subject(:child_form_instance) { ChildTestForm.new }

    let(:base_test_form_class) do
      Class.new(described_class) do
        attribute :foo, :string
        has_many :widgets, :gadgets, prepopulate: true
      end
    end

    let(:child_test_form_class) do
      Class.new(base_test_form_class) do
        has_many :thingamabobs, prepopulate: true
      end
    end

    let(:widget_form_class) do
      Class.new(described_class) do
        attribute :fake_attr, :string
      end
    end

    let(:gadget_form_class) do
      Class.new(described_class) do
        attribute :fake_attr, :string
      end
    end

    let(:thingamabob_form_class) do
      Class.new(described_class) do
        attribute :fake_attr, :string
      end
    end

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('GadgetForm', gadget_form_class)
      stub_const('ThingamabobForm', thingamabob_form_class)
      stub_const('TestForm', base_test_form_class)
      stub_const('ChildTestForm', child_test_form_class)
    end

    it 'merges nested attribute definitions from parent and child' do
      expect(ChildTestForm.permitted_params).to include({ widgets_attributes: [:fake_attr] },
                                                        { gadgets_attributes: [:fake_attr] },
                                                        { thingamabobs_attributes: [:fake_attr] })
    end

    it 'merges nested attributes options from parent and child' do
      expect(ChildTestForm.nested_attributes_options.keys).to eq(%w[widgets gadgets thingamabobs])
    end

    it 'supports render preparation across inherited nested associations' do
      child_form_instance.prepopulate!

      expect(child_form_instance.widgets).to be_present
      expect(child_form_instance.gadgets).to be_present
      expect(child_form_instance.thingamabobs).to be_present
    end
  end

  describe '.loggable_errors' do
    subject(:form) { TestForm.new(widgets_attributes: [{}]) }

    let(:test_form_class) do
      Class.new(described_class) do
        attribute :foo, :string
        validates :foo, presence: true, on: :deposit
        has_many :widgets
      end
    end

    let(:widget_form_class) do
      Class.new(described_class) do
        attribute :fake_attr, :string
        validates :fake_attr, presence: true, on: :deposit
      end
    end

    before do
      stub_const('WidgetForm', widget_form_class)
      stub_const('TestForm', test_form_class)
    end

    it 'returns an empty array when there are no errors' do
      expect(form).to be_valid
      expect(form.loggable_errors).to be_empty
    end

    it 'returns loggable errors when there are errors' do
      expect(form.valid?(:deposit)).to be false
      expect(form.loggable_errors).to eq ['Test foo: blank', "Test widgets[0].fake_attr: Can't be blank"]
    end
  end
end
