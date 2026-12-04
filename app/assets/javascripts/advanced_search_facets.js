$(document).on('click', '.advanced-facet-picker', function(event) {
  event.preventDefault();
  let url = new URL(this.formAction, window.location.href);
  url.searchParams.set('advanced_facet_picker', '1');
  $.ajax({ url: url.toString() }).fail(Blacklight.modal.onFailure).done(Blacklight.modal.receiveAjax);
});

$(document).on('loaded.blacklight.blacklight-modal', '#blacklight-modal', function() {
  let picker = this.querySelector('.advanced-facet-picker-form');
  if (!picker) {
    return;
  }
  let list = Array.from(document.querySelectorAll('form.advanced .advanced-search-facet-values')).find(function(element) {
    return element.dataset.facetField === picker.dataset.facetField;
  });
  if (!list) {
    return;
  }
  let selected = Array.from(list.querySelectorAll('input:checked')).map(function(input) { return input.value; });
  picker.querySelectorAll('input[type=checkbox]').forEach(function (input) {
    input.checked = selected.includes(input.value);
  });
});

$(document).on('change', '#blacklight-modal .advanced-facet-picker-form input[type=checkbox]', function() {
  let picker = this.closest('.advanced-facet-picker-form');
  let list = Array.from(document.querySelectorAll('form.advanced .advanced-search-facet-values')).find(function (element) {
    return element.dataset.facetField === picker.dataset.facetField;
  });
  if (!list) {
    return;
  }
  let control = Array.from(list.querySelectorAll('input[type=checkbox]')).find((input) => input.value === this.value);
  if (!control) {
    let item = document.createElement('li');
    let label = document.createElement('label');
    control = document.createElement('input');
    control.type = 'checkbox';
    control.name = this.name;
    control.value = this.value;
    label.append(control, document.createTextNode(' ' + this.closest('li').querySelector('.facet-label').textContent));
    item.append(label);
    list.append(item);
  }
  control.checked = this.checked;
});

$(document).on('submit', '#blacklight-modal .advanced-facet-picker-form', function(event) {
  // Identify the button that submitted the form so pagination/sorting can be handled via XHR, while applying selections follows the normal form path.
  let submitter = event.submitter || (event.originalEvent && event.originalEvent.submitter);

  if (!submitter) {
    // Let normal form submission proceed when the submitter is unavailable.
    return;
  }

  if (submitter.name === 'advanced_facet_apply') {
    // Force a full-page navigation back to advanced search so JS drivers don't
    // remain in modal context after applying selections.
    event.preventDefault();
    let url = new URL(this.action, window.location.href);
    let formData = new FormData(this);
    formData.forEach(function(value, name) {
      if (name === 'advanced_facet_apply') {
        return;
      }
      url.searchParams.append(name, value);
    });
    url.searchParams.set('advanced_facet_apply', submitter.value || '1');
    window.location.assign(url.toString());
    return;
  }

  event.preventDefault();
  let url = new URL(this.action, window.location.href);
  url.searchParams.set('advanced_facet_picker', '1');
  let page = '1';
  let sort = this.elements['facet.sort'] && this.elements['facet.sort'].value;
  if (submitter.name === 'facet.page') {
    page = submitter.value;
  } else if (submitter.name === 'facet.sort') {
    sort = submitter.value;
  }
  url.searchParams.set('facet.page', page);
  if (sort) {
    url.searchParams.set('facet.sort', sort);
  }
  $.ajax({ url: url.toString() }).fail(Blacklight.modal.onFailure).done(Blacklight.modal.receiveAjax);
});
