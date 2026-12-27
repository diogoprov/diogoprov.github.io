/* Small world map of site visits per country (home page).
   Reads the daily GoatCounter summary written by .github/workflows/visits.yml
   on the `visits-data` branch. The box stays hidden until there is data, so a
   missing file never leaves an empty map on the page.
   Idea adapted from the visitor map in Larissa S. M. Sugai's bioacoustics course. */
(function () {
  var box = document.getElementById('visit-map');
  if (!box || !window.fetch) return;
  var COLORS = ['#a9cdd8', '#74adbe', '#418ba3', '#1c6e8c', '#144f64'];
  var getJson = function (url) {
    return fetch(url, { cache: 'no-cache' }).then(function (r) {
      if (!r.ok) throw new Error(r.status);
      return r.json();
    });
  };
  var count = function (n) {
    return Number(n).toLocaleString('en') + (n === 1 ? ' visit' : ' visits');
  };
  var names = new Intl.DisplayNames(['en'], { type: 'region' });

  Promise.all([getJson(box.dataset.visits), getJson(box.dataset.world)]).then(function (res) {
    var data = res[0], world = res[1], NS = 'http://www.w3.org/2000/svg';
    var byId = {}, max = 0;
    // GoatCounter leaves the id empty when it cannot tell the country
    var countries = data.countries.filter(function (c) {
      return c.visits > 0 && /^[A-Z]{2}$/.test(c.id);
    });
    if (!countries.length) return;
    countries.forEach(function (c) { byId[c.id] = c.visits; max = Math.max(max, c.visits); });
    // Log scale: one dominant country must not wash out the others
    var color = function (v) {
      return COLORS[max < 2 ? 2 : Math.min(4, Math.floor(5 * Math.log(v) / Math.log(max)))];
    };

    var svg = document.createElementNS(NS, 'svg');
    svg.setAttribute('viewBox', '0 0 ' + world.w + ' ' + world.h);
    svg.setAttribute('role', 'img');
    svg.setAttribute('aria-label', 'World map of site visits: ' + countries.map(function (c) {
      return names.of(c.id) + ', ' + count(c.visits);
    }).join('; '));
    Object.keys(world.p).forEach(function (id) {
      var path = document.createElementNS(NS, 'path');
      path.setAttribute('d', world.p[id]);
      path.dataset.id = id;
      if (byId[id]) path.style.fill = color(byId[id]);
      svg.appendChild(path);
    });

    var since = new Date(data.since + 'T00:00:00Z')
      .toLocaleDateString('en', { month: 'long', year: 'numeric', timeZone: 'UTC' });
    var summary = count(data.total) + ' from ' + countries.length +
      (countries.length === 1 ? ' country' : ' countries') + ' since ' + since;
    var caption = box.querySelector('.visit-map-caption');
    caption.textContent = summary;

    // The caption doubles as the tooltip: a floating one would cover a map this small
    var show = function (e) {
      var id = e.target.dataset && e.target.dataset.id;
      caption.textContent = id ? names.of(id) + ': ' + count(byId[id] || 0) : summary;
    };
    svg.addEventListener('pointermove', show);
    svg.addEventListener('pointerdown', show);
    svg.addEventListener('pointerleave', function (e) {
      if (e.pointerType === 'mouse') caption.textContent = summary;
    });

    box.insertBefore(svg, caption);
    box.hidden = false;
  }).catch(function () { /* no data yet: keep the box hidden */ });
})();
