const MG_BOUNDS = [[-23.35, -51.30], [-13.85, -39.60]];
const BRAZIL_BOUNDS = [[-34.0, -74.0], [6.0, -32.0]];

const state = {
  summary: null,
  municipalities: [],
  municipalityGeoJson: null,
  thematicEnabled: true,
  thematicMetric: "estabelecimentos",
  facilitiesEnabled: true,
  pickHomeMode: false,
  home: null,
  selectedFacility: null,
  compare: [],
  facilityItems: [],
  currentMunicipalityFeature: null,
  searchTimer: null,
  mapMoveTimer: null,
};

const map = L.map('map', {
  zoomControl: true,
  minZoom: 4,
  maxZoom: 18,
  maxBounds: BRAZIL_BOUNDS,
  maxBoundsViscosity: 0.85,
  preferCanvas: false,
});
map.fitBounds(MG_BOUNDS);

L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
  maxZoom: 19,
  attribution: '&copy; OpenStreetMap contributors',
}).addTo(map);

const municipalityLayer = L.geoJSON(null, {
  style: municipalityStyle,
  onEachFeature: onMunicipalityFeature,
}).addTo(map);

const facilityLayer = L.layerGroup().addTo(map);
// Os pontos ficam acima dos polígonos e das áreas de cobertura em qualquer zoom.
map.createPane('facilityPane');
map.getPane('facilityPane').style.zIndex = 450;
const facilityRenderer = L.svg({ padding: 0.5, pane: 'facilityPane' });
// O nome do município fica em um indicador fixo, sem cobrir o cursor.
let municipalityHoverIndex = [];
let lastPointer = null;
let municipalityHoverFrame = null;
let municipalityMapMoving = false;
const relationshipLayer = L.layerGroup().addTo(map);
const coverageLayer = L.geoJSON(null, {
  interactive: false,
  style: { color: '#1954a6', weight: 2, fillColor: '#6f9edb', fillOpacity: 0.15 },
}).addTo(map);

let homeMarker = null;
let focusedFacilityMarker = null;

const els = {
  globalSearch: document.getElementById('globalSearch'),
  searchResults: document.getElementById('searchResults'),
  municipalitySelect: document.getElementById('municipalitySelect'),
  categorySelect: document.getElementById('categorySelect'),
  legalGroupSelect: document.getElementById('legalGroupSelect'),
  susSelect: document.getElementById('susSelect'),
  radiusSelect: document.getElementById('radiusSelect'),
  thematicMetricSelect: document.getElementById('thematicMetricSelect'),
  useLocationButton: document.getElementById('useLocationButton'),
  pickLocationButton: document.getElementById('pickLocationButton'),
  clearHomeButton: document.getElementById('clearHomeButton'),
  homeStatus: document.getElementById('homeStatus'),
  resetFiltersButton: document.getElementById('resetFiltersButton'),
  nearbyEmpty: document.getElementById('nearbyEmpty'),
  nearbyList: document.getElementById('nearbyList'),
  nearbyCount: document.getElementById('nearbyCount'),
  municipalityProfile: document.getElementById('municipalityProfile'),
  municipalityMetric: document.getElementById('municipalityMetric'),
  facilityMetric: document.getElementById('facilityMetric'),
  mapHint: document.getElementById('mapHint'),
  municipalityHover: document.getElementById('municipalityHover'),
  municipalityHoverName: document.getElementById('municipalityHoverName'),
  loadingToast: document.getElementById('loadingToast'),
  fitMgButton: document.getElementById('fitMgButton'),
  toggleThemeButton: document.getElementById('toggleThemeButton'),
  toggleFacilitiesButton: document.getElementById('toggleFacilitiesButton'),
  detailDrawer: document.getElementById('detailDrawer'),
  detailContent: document.getElementById('detailContent'),
  closeDetailButton: document.getElementById('closeDetailButton'),
  aboutButton: document.getElementById('aboutButton'),
  compareTopButton: document.getElementById('compareTopButton'),
  compareBadge: document.getElementById('compareBadge'),
  modalBackdrop: document.getElementById('modalBackdrop'),
  modalContent: document.getElementById('modalContent'),
  closeModalButton: document.getElementById('closeModalButton'),
};

function escapeHtml(value) {
  return String(value ?? '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#039;');
}

function susLabel(value) {
  return value === true ? 'Vinculado ao SUS' : value === false ? 'Não vinculado ao SUS' : 'Não informado';
}

function formatNumber(value) {
  return new Intl.NumberFormat('pt-BR').format(Number(value || 0));
}

function categoryColor(category) {
  const colors = {
    'Atenção básica': '#147d6f',
    'Hospital': '#b64934',
    'Urgência e emergência': '#d27a20',
    'Clínica / Policlínica': '#4e70a8',
    'Consultório isolado': '#7f8fbc',
    'Diagnóstico': '#7357a0',
    'Saúde mental': '#b25783',
    'Assistência farmacêutica': '#617d32',
    'Outros': '#6f7a82',
  };
  return colors[category] || colors.Outros;
}

const thematicMetrics = {
  estabelecimentos: { title: 'Estabelecimentos por município', breaks: [10,25,50,100], labels: ['0–10','11–25','26–50','51–100','Mais de 100'] },
  populacao: { title: 'População estimada (2026)', breaks: [10000,25000,50000,100000], labels: ['Até 10 mil','> 10–25 mil','> 25–50 mil','> 50–100 mil','Mais de 100 mil'] },
  densidade_demografica: { title: 'Densidade (hab./km²)', breaks: [10,25,50,100], labels: ['Até 10','> 10–25','> 25–50','> 50–100','Mais de 100'] },
  estabelecimentos_por_10_mil: { title: 'Estabelecimentos / 10 mil hab.', breaks: [5,10,20,40], labels: ['Até 5','> 5–10','> 10–20','> 20–40','Mais de 40'] },
};

function municipalityFill(count) {
  if (count == null || !Number.isFinite(Number(count))) return '#d5dbe4';
  const metric = thematicMetrics[state.thematicMetric];
  const colors = ['#e6effb','#bed5f4','#84afe8','#467dc5','#164580'];
  const index = metric.breaks.findIndex(max => Number(count) <= max);
  return colors[index < 0 ? 4 : index];
}

function updateThematicLegend() {
  const metric = thematicMetrics[state.thematicMetric];
  const legend = document.getElementById('legend');
  legend.querySelector('strong').textContent = metric.title;
  legend.querySelectorAll('div span').forEach((span, i) => { span.textContent = metric.labels[i]; });
}

function formatIndicator(value, digits = 1) {
  return value == null ? '—' : Number(value).toLocaleString('pt-BR', {maximumFractionDigits: digits});
}

function municipalityStyle(feature) {
  const count = feature?.properties?.[state.thematicMetric];
  return {
    color: '#ffffff',
    weight: state.thematicEnabled ? 0.7 : 0.9,
    opacity: 0.95,
    fillColor: state.thematicEnabled ? municipalityFill(count) : '#dfe7f2',
    fillOpacity: state.thematicEnabled ? 0.58 : 0.13,
  };
}

function showLoading(show, text = 'Carregando dados…') {
  els.loadingToast.textContent = text;
  els.loadingToast.classList.toggle('hidden', !show);
}

async function api(url) {
  const response = await fetch(url);
  if (!response.ok) {
    const payload = await response.json().catch(() => ({}));
    throw new Error(payload.error || `Erro HTTP ${response.status}`);
  }
  return response.json();
}

async function initialize() {
  restoreHome();
  wireEvents();
  showLoading(true, 'Preparando mapa…');
  try {
    await Promise.all([loadSummary(), loadMunicipalityList(), loadMunicipalityMap()]);
    await loadVisibleFacilities();
  } catch (error) {
    console.error(error);
    showMessage('Não foi possível carregar os dados. Verifique se a importação Docker terminou.', true);
  } finally {
    showLoading(false);
  }
}

async function loadSummary() {
  const data = await api('/api/summary');
  state.summary = data;
  els.municipalityMetric.textContent = formatNumber(data.municipios);
  els.facilityMetric.textContent = formatNumber(data.estabelecimentos);

  els.categorySelect.innerHTML = '<option value="Todos">Todos os serviços</option>';
  data.categorias.forEach(item => {
    const option = document.createElement('option');
    option.value = item.categoria;
    option.textContent = `${item.categoria} (${formatNumber(item.quantidade)})`;
    els.categorySelect.appendChild(option);
  });
}

async function loadMunicipalityList() {
  const data = await api('/api/municipios/list');
  state.municipalities = data;
  data.forEach(item => {
    const option = document.createElement('option');
    option.value = item.cd_mun;
    option.textContent = `${item.nome} (${formatNumber(item.estabelecimentos)})`;
    els.municipalitySelect.appendChild(option);
  });
}

async function loadMunicipalityMap() {
  const data = await api('/api/municipios');
  state.municipalityGeoJson = data;
  municipalityLayer.clearLayers();
  municipalityLayer.addData(data);
  municipalityHoverIndex = [];
  municipalityLayer.eachLayer(layer => {
    const geometry = layer.feature.geometry;
    const polygons = geometry.type === 'Polygon' ? [geometry.coordinates] : geometry.coordinates;
    municipalityHoverIndex.push({layer, bounds: layer.getBounds(), polygons});
  });
  updateMunicipalityHover();
}

function onMunicipalityFeature(feature, layer) {
  const p = feature.properties;
  // O hover é calculado pela posição geográfica, sem depender do elemento SVG sob o mouse.
  layer.on('click', async () => {
    if (state.pickHomeMode) return;
    state.currentMunicipalityFeature = feature;
    els.municipalitySelect.value = p.cd_mun;
    await showMunicipalityProfile(p.cd_mun);
    await loadVisibleFacilities(true);
    if (state.home) await refreshNearest();
  });
}

function ringContains(ring, lng, lat) {
  let inside = false;
  for (let i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    const [xi, yi] = ring[i], [xj, yj] = ring[j];
    if ((yi > lat) !== (yj > lat) && lng < (xj - xi) * (lat - yi) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}
let hoveredMunicipality = null;
function clearMunicipalityHover() {
  if (hoveredMunicipality) municipalityLayer.resetStyle(hoveredMunicipality);
  hoveredMunicipality = null;
  els.municipalityHover.classList.add('hidden');
}
function updateMunicipalityHover() {
  if (municipalityMapMoving || !lastPointer || !municipalityHoverIndex.length) return;
  const latlng = map.mouseEventToLatLng(lastPointer);
  const match = municipalityHoverIndex.find(({bounds, polygons}) => bounds.contains(latlng) &&
    polygons.some(p => ringContains(p[0], latlng.lng, latlng.lat) && !p.slice(1).some(r => ringContains(r, latlng.lng, latlng.lat))));
  if (!match) { clearMunicipalityHover(); return; }
  if (hoveredMunicipality !== match.layer) {
    clearMunicipalityHover();
    hoveredMunicipality = match.layer;
    hoveredMunicipality.setStyle({weight: 1.8, color: '#1954a6'});
    els.municipalityHoverName.textContent = match.layer.feature.properties.nome;
    els.municipalityHover.classList.remove('hidden');
  }
}
function scheduleMunicipalityHover() {
  if (municipalityHoverFrame !== null) return;
  municipalityHoverFrame = requestAnimationFrame(() => {
    municipalityHoverFrame = null;
    updateMunicipalityHover();
  });
}

async function showMunicipalityProfile(cdMun) {
  try {
    const data = await api(`/api/municipios/${encodeURIComponent(cdMun)}/stats`);
    els.municipalityProfile.innerHTML = `
      <p class="eyebrow">Perfil municipal</p>
      <h3>${escapeHtml(data.nome)}</h3>
      <div class="profile-grid">
        <div class="profile-stat"><span>População (${escapeHtml(data.ano_populacao || '—')})</span><strong>${formatIndicator(data.populacao, 0)}</strong></div>
        <div class="profile-stat"><span>Densidade demográfica</span><strong>${formatIndicator(data.densidade_demografica)} hab./km²</strong></div>
        <div class="profile-stat"><span>Estab. por 10 mil hab.</span><strong>${formatIndicator(data.estabelecimentos_por_10_mil)}</strong></div>
        <div class="profile-stat"><span>Hab. por estabelecimento</span><strong>${formatIndicator(data.habitantes_por_estabelecimento, 0)}</strong></div>
        <div class="profile-stat"><span>Estabelecimentos</span><strong>${formatNumber(data.estabelecimentos)}</strong></div>
        <div class="profile-stat"><span>Área</span><strong>${Number(data.area_km2).toLocaleString('pt-BR', {maximumFractionDigits: 0})} km²</strong></div>
      </div>
      <div>
        ${data.categorias.map(c => `
          <div class="profile-category"><span>${escapeHtml(c.categoria)}</span><strong>${formatNumber(c.quantidade)}</strong></div>
        `).join('')}
      </div>
    `;
    els.municipalityProfile.insertAdjacentHTML('beforeend', '<p class="muted">IBGE: população estimada em 01/07/2026. CNES: recorte de janeiro/2026. Indicadores não medem capacidade assistencial.</p>');
    els.municipalityProfile.classList.remove('hidden');
  } catch (error) {
    console.error(error);
  }
}

function currentQueryParams(includeBbox = true) {
  const params = new URLSearchParams();
  const municipio = els.municipalitySelect.value;
  const categoria = els.categorySelect.value;
  if (municipio) params.set('municipio', municipio);
  if (categoria && categoria !== 'Todos') params.set('categoria', categoria);
  if (els.legalGroupSelect.value) params.set('grupo_natureza_juridica', els.legalGroupSelect.value);
  if (els.susSelect.value) params.set('vinc_sus', els.susSelect.value);
  if (state.home) {
    params.set('lat', state.home.lat);
    params.set('lng', state.home.lng);
    params.set('radius_km', els.radiusSelect.value);
  }
  if (includeBbox) {
    const b = map.getBounds();
    params.set('bbox', [b.getWest(), b.getSouth(), b.getEast(), b.getNorth()].join(','));
  }
  return params;
}

let facilityRequest = 0;
async function loadVisibleFacilities(force = false) {
  const requestId = ++facilityRequest;
  if (!state.facilitiesEnabled) {
    facilityLayer.clearLayers();
    els.mapHint.classList.add('hidden');
    return;
  }

  const hasFilter = Boolean(els.municipalitySelect.value || els.categorySelect.value !== 'Todos' || els.legalGroupSelect.value || els.susSelect.value);
  if (!force && map.getZoom() < 8 && !hasFilter && !state.home) {
    facilityLayer.clearLayers();
    els.mapHint.textContent = 'Aproxime o mapa ou aplique um filtro para visualizar os estabelecimentos.';
    els.mapHint.classList.remove('hidden');
    return;
  }

  els.mapHint.classList.add('hidden');
  const params = currentQueryParams(true);
  params.set('limit', '2500');

  try {
    const data = await api(`/api/estabelecimentos?${params.toString()}`);
    if (requestId !== facilityRequest || !state.facilitiesEnabled) return;
    state.facilityItems = data.items;
    renderFacilityMarkers(data.items);
    if (data.truncated) {
      els.mapHint.textContent = `Exibindo ${formatNumber(data.limit)} de ${formatNumber(data.total)} pontos. Aproxime o mapa para detalhar.`;
      els.mapHint.classList.remove('hidden');
    }
  } catch (error) {
    console.error(error);
  }
}

function renderFacilityMarkers(items) {
  facilityLayer.clearLayers();
  const seenLocations = new Set();
  items.forEach(item => {
    const key = `${item.latitude},${item.longitude}`;
    if (seenLocations.has(key)) return;
    seenLocations.add(key);
    if (Number(item.quantidade_local) > 1) {
      const count = Number(item.quantidade_local);
      const marker = L.marker([item.latitude, item.longitude], {
        pane: 'facilityPane',
        icon: L.divIcon({ className: 'shared-location-marker', html: `<span>${count}</span>`, iconSize: [25, 25], iconAnchor: [12, 12] }),
        title: `${count} estabelecimentos na mesma coordenada`,
        alt: `${count} estabelecimentos na mesma coordenada`,
        bubblingMouseEvents: true,
        keyboard: true,
      });
      marker.bindTooltip(`${count} estabelecimentos nesta coordenada`, { direction: 'bottom', interactive: false });
      marker.on('click', () => { if (!state.pickHomeMode) showSharedLocation(item); });
      facilityLayer.addLayer(marker);
      return;
    }
    const marker = L.circleMarker([item.latitude, item.longitude], {
      radius: map.getZoom() >= 15 ? 6 : (map.getZoom() >= 12 ? 5 : 3.5),
      pane: 'facilityPane',
      color: '#ffffff',
      weight: 1,
      fillColor: categoryColor(item.categoria),
      fillOpacity: 0.88,
      renderer: facilityRenderer,
    });
    marker.bindTooltip(escapeHtml(item.nome_fantasia), { direction: 'bottom', interactive: false });
    marker.on('click', () => { if (!state.pickHomeMode) selectFacility(item); });
    facilityLayer.addLayer(marker);
  });
}

let sharedLocationRequest = 0;
async function showSharedLocation(item) {
  const requestId = ++sharedLocationRequest;
  const filterRequest = facilityRequest;
  try {
    const params = currentQueryParams(false);
    const items = await api(`/api/estabelecimentos/${item.id}/local?${params.toString()}`);
    if (requestId !== sharedLocationRequest || filterRequest !== facilityRequest || state.pickHomeMode) return;
    if (!items.length) { showMessage('Nenhum estabelecimento neste local com os filtros atuais.'); return; }
    els.modalContent.innerHTML = `
      <p class="eyebrow">Localização compartilhada</p>
      <h2>${formatNumber(items.length)} estabelecimentos</h2>
      <p class="about-copy">Registros CNES distintos com coordenadas iguais. A coincidência não indica vínculo jurídico nem garante que os endereços sejam iguais.</p>
      <div class="shared-location-list">${items.map((r, i) => `
        <button type="button" class="nearby-item shared-location-item" data-index="${i}">
          <strong>${escapeHtml(r.nome_fantasia)}</strong>
          <span class="nearby-meta">${escapeHtml(r.categoria)} · ${escapeHtml(r.grupo_natureza_juridica || 'Não informado')} · ${susLabel(r.vinc_sus)} · CNES ${escapeHtml(r.cnes)}</span>
          <span class="nearby-meta">${escapeHtml(addressText(r))}</span>
        </button>`).join('')}</div>`;
    els.modalContent.querySelectorAll('.shared-location-item').forEach(button => {
      button.addEventListener('click', () => { closeModal(); selectFacility(items[Number(button.dataset.index)]); });
    });
    openModal();
  } catch (error) {
    console.error(error);
    showMessage('Não foi possível consultar os estabelecimentos desta localização.', true);
  }
}

function homeIcon() {
  return L.divIcon({ className: '', html: '<div class="home-marker"></div>', iconSize: [30, 30], iconAnchor: [14, 28] });
}

function setHome(lat, lng, options = {}) {
  state.home = { lat: Number(lat), lng: Number(lng) };
  localStorage.setItem('geosaude_home', JSON.stringify(state.home));

  if (homeMarker) map.removeLayer(homeMarker);
  homeMarker = L.marker([state.home.lat, state.home.lng], { icon: homeIcon(), draggable: true }).addTo(map);
  homeMarker.bindTooltip('Minha residência', { permanent: false, direction: 'top' });
  homeMarker.on('dragend', event => {
    const p = event.target.getLatLng();
    setHome(p.lat, p.lng, { pan: false });
  });

  updateHomeStatus();
  if (options.pan !== false) map.setView([state.home.lat, state.home.lng], Math.max(map.getZoom(), 12));
  refreshNearest();
  refreshSelectedDistance();
  loadVisibleFacilities(true);
}

function restoreHome() {
  try {
    const raw = localStorage.getItem('geosaude_home');
    if (!raw) return;
    const home = JSON.parse(raw);
    if (Number.isFinite(home.lat) && Number.isFinite(home.lng)) {
      setTimeout(() => setHome(home.lat, home.lng, { pan: false }), 0);
    }
  } catch (_) {
    localStorage.removeItem('geosaude_home');
  }
}

function clearHome() {
  state.home = null;
  nearestRequest++;
  localStorage.removeItem('geosaude_home');
  if (homeMarker) map.removeLayer(homeMarker);
  homeMarker = null;
  relationshipLayer.clearLayers();
  coverageLayer.clearLayers();
  updateHomeStatus();
  els.nearbyList.classList.add('hidden');
  els.nearbyEmpty.classList.remove('hidden');
  els.nearbyCount.textContent = '—';
  els.nearbyEmpty.innerHTML = '<strong>Defina sua residência</strong><p>Os estabelecimentos mais próximos aparecerão aqui.</p>';
  refreshSelectedDistance();
  loadVisibleFacilities(true);
}

function updateHomeStatus() {
  if (!state.home) {
    els.homeStatus.classList.add('empty');
    els.homeStatus.querySelector('strong').textContent = 'Residência não definida';
    els.homeStatus.querySelector('small').textContent = 'A localização fica somente neste navegador.';
    els.clearHomeButton.classList.add('hidden');
    return;
  }
  els.homeStatus.classList.remove('empty');
  els.homeStatus.querySelector('strong').textContent = 'Residência definida';
  els.homeStatus.querySelector('small').textContent = `${state.home.lat.toFixed(5)}, ${state.home.lng.toFixed(5)}`;
  els.clearHomeButton.classList.remove('hidden');
}

let nearestRequest = 0;
async function refreshNearest() {
  const requestId = ++nearestRequest;
  if (!state.home) return;
  const params = new URLSearchParams({
    lat: state.home.lat,
    lng: state.home.lng,
    radius_km: els.radiusSelect.value,
    limit: '12',
  });
  if (els.categorySelect.value !== 'Todos') params.set('categoria', els.categorySelect.value);
  if (els.legalGroupSelect.value) params.set('grupo_natureza_juridica', els.legalGroupSelect.value);
  if (els.susSelect.value) params.set('vinc_sus', els.susSelect.value);
  if (els.municipalitySelect.value) params.set('municipio', els.municipalitySelect.value);

  try {
    els.nearbyCount.textContent = '…';
    const data = await api(`/api/nearest?${params.toString()}`);
    if (requestId === nearestRequest) renderNearby(data.items);
  } catch (error) {
    console.error(error);
    if (requestId === nearestRequest) renderNearby([]);
  }
}

function renderNearby(items) {
  els.nearbyCount.textContent = items.length;
  if (!items.length) {
    els.nearbyList.classList.add('hidden');
    els.nearbyEmpty.classList.remove('hidden');
    els.nearbyEmpty.innerHTML = `
      <div class="empty-icon">⌖</div>
      <strong>Nenhum resultado no raio atual</strong>
      <p>Aumente o raio ou remova algum filtro.</p>
    `;
    return;
  }

  els.nearbyEmpty.classList.add('hidden');
  els.nearbyList.classList.remove('hidden');
  els.nearbyList.innerHTML = items.map((item, index) => `
    <div class="nearby-item" data-id="${item.id}">
      <div class="nearby-row">
        <span class="rank">${index + 1}</span>
        <div>
          <strong>${escapeHtml(item.nome_fantasia)}</strong>
          <div class="nearby-meta">${escapeHtml(item.categoria)} · ${escapeHtml(item.municipio_nome)} · ${susLabel(item.vinc_sus)}</div>
        </div>
        <span class="distance">${Number(item.distancia_km).toLocaleString('pt-BR')} km</span>
      </div>
    </div>
  `).join('');

  els.nearbyList.querySelectorAll('.nearby-item').forEach((el, index) => {
    el.addEventListener('click', () => selectFacility(items[index]));
  });
}

let detailRequest = 0;
async function fetchFacility(item) {
  const params = state.home ? `?lat=${state.home.lat}&lng=${state.home.lng}` : '';
  return api(`/api/estabelecimentos/${item.id}${params}`);
}
function drawRelationship(item) {
  relationshipLayer.clearLayers();
  if (state.home && item) L.polyline([
    [state.home.lat, state.home.lng], [item.latitude, item.longitude],
  ], { color: '#d85b3f', weight: 2.5, dashArray: '7 7', opacity: 0.9, interactive: false }).addTo(relationshipLayer);
}
async function refreshSelectedDistance() {
  const item = state.selectedFacility;
  if (!item) return;
  const requestId = ++detailRequest;
  drawRelationship(item);
  try {
    const updated = await fetchFacility(item);
    if (requestId !== detailRequest) return;
    state.selectedFacility = updated;
    if (!els.detailDrawer.classList.contains('hidden')) showFacilityDetail(updated);
  } catch (error) { console.error(error); }
}
async function selectFacility(item) {
  if (!item || !item.id) return;
  state.selectedFacility = item;
  const requestId = ++detailRequest;
  try { item = await fetchFacility(item); } catch (error) { console.error(error); showMessage('Não foi possível consultar o estabelecimento.', true); return; }
  if (requestId !== detailRequest) return;
  state.selectedFacility = item;
  coverageLayer.clearLayers();
  if (focusedFacilityMarker) map.removeLayer(focusedFacilityMarker);
  focusedFacilityMarker = L.circleMarker([item.latitude, item.longitude], {
    radius: 8, color: '#17263c', weight: 2,
    fillColor: categoryColor(item.categoria), fillOpacity: 1, interactive: false,
  }).addTo(map);
  drawRelationship(item);
  map.panTo([item.latitude, item.longitude]);
  showFacilityDetail(item);
}

function addressText(item) {
  const parts = [];
  if (item.logradouro) parts.push(item.logradouro);
  if (item.numero) parts.push(item.numero);
  if (item.complemento) parts.push(item.complemento);
  if (item.bairro) parts.push(item.bairro);
  if (item.municipio_nome) parts.push(`${item.municipio_nome} - MG`);
  if (item.cep) parts.push(`CEP ${String(item.cep).replace(/^(\d{5})(\d{3})$/, '$1-$2')}`);
  return parts.join(', ') || 'Endereço não informado';
}

function showFacilityDetail(item) {
  const compared = state.compare.some(x => x.id === item.id);
  const distance = item.distancia_km != null
    ? `${Number(item.distancia_km).toLocaleString('pt-BR')} km em linha reta`
    : 'Defina sua residência para calcular';

  els.detailContent.innerHTML = `
    <span class="detail-label">${escapeHtml(item.categoria)}</span>
    <h2>${escapeHtml(item.nome_fantasia)}</h2>
    <p class="muted">${escapeHtml(item.tipo || 'Tipo não informado')}</p>

    <div class="detail-grid">
      <div class="detail-row"><span>Distância da residência</span><strong>${escapeHtml(distance)}</strong></div>
      <div class="detail-row"><span>Município</span><strong>${escapeHtml(item.municipio_nome || '—')}</strong></div>
      <div class="detail-row"><span>Endereço</span><strong>${escapeHtml(addressText(item))}</strong></div>
      <div class="detail-row"><span>Grupo jurídico</span><strong>${escapeHtml(item.grupo_natureza_juridica || 'Não informado')}</strong></div>
      <div class="detail-row"><span>Natureza jurídica</span><strong>${escapeHtml(item.natureza_juridica || 'Não informada')}</strong></div>
      <div class="detail-row"><span>Vínculo com o SUS</span><strong>${susLabel(item.vinc_sus)}</strong></div>
      <div class="detail-row"><span>CNES</span><strong>${escapeHtml(item.cnes || '—')}</strong></div>
      ${item.telefone ? `<div class="detail-row"><span>Telefone</span><strong>${escapeHtml(item.telefone)}</strong></div>` : ''}
    </div>

    <div class="detail-actions">
      <button id="compareFacilityButton" class="small-button ${compared ? '' : 'primary'}">${compared ? 'Remover da comparação' : 'Comparar estabelecimento'}</button>
      <button id="centerFacilityButton" class="small-button">Centralizar no mapa</button>
    </div>

    <div class="coverage-controls">
      <strong>Visualizar área de cobertura</strong>
      <div class="coverage-buttons">
        <button class="small-button coverage-button" data-radius="2">2 km</button>
        <button class="small-button coverage-button" data-radius="5">5 km</button>
        <button class="small-button coverage-button" data-radius="10">10 km</button>
        <button class="small-button" id="clearCoverageButton">Limpar</button>
      </div>
    </div>
  `;
  els.detailDrawer.classList.remove('hidden');

  document.getElementById('compareFacilityButton').addEventListener('click', () => toggleCompare(item));
  document.getElementById('centerFacilityButton').addEventListener('click', () => map.setView([item.latitude, item.longitude], 14));
  document.querySelectorAll('.coverage-button').forEach(button => {
    button.addEventListener('click', () => showCoverage(item.id, button.dataset.radius));
  });
  document.getElementById('clearCoverageButton').addEventListener('click', () => coverageLayer.clearLayers());
}

async function showCoverage(id, radius) {
  try {
    showLoading(true, `Calculando cobertura de ${radius} km…`);
    const feature = await api(`/api/estabelecimentos/${id}/coverage?radius_km=${radius}`);
    coverageLayer.clearLayers();
    coverageLayer.addData(feature);
    const bounds = coverageLayer.getBounds();
    if (bounds.isValid()) map.fitBounds(bounds, { padding: [30, 30] });
  } catch (error) {
    console.error(error);
  } finally {
    showLoading(false);
  }
}

function toggleCompare(item) {
  const index = state.compare.findIndex(x => x.id === item.id);
  if (index >= 0) {
    state.compare.splice(index, 1);
  } else {
    if (state.compare.length >= 3) {
      showMessage('A comparação aceita até 3 estabelecimentos.', true);
      return;
    }
    state.compare.push(item);
  }
  updateCompareUi();
  if (!els.detailDrawer.classList.contains('hidden')) showFacilityDetail(item);
}

function updateCompareUi() {
  els.compareBadge.textContent = state.compare.length;
  els.compareTopButton.classList.toggle('hidden', state.compare.length < 2);
}

async function showComparison() {
  sharedLocationRequest++;
  if (state.compare.length < 2) return;
  let items;
  try { items = await Promise.all(state.compare.map(fetchFacility)); }
  catch (error) { showMessage('Não foi possível atualizar a comparação.', true); return; }
  const cell = fn => items.map(fn).join('');
  els.modalContent.innerHTML = `
    <p class="eyebrow">Comparação</p>
    <h2>Estabelecimentos selecionados</h2>
    <p class="about-copy">Compare localização, tipo e distância em linha reta a partir da residência definida.</p>
    <div class="compare-grid" style="grid-template-columns: 135px repeat(${items.length}, 1fr)">
      <div class="label"></div>${cell(i => `<div class="head">${escapeHtml(i.nome_fantasia)}</div>`)}
      <div class="label">Distância</div>${cell(i => `<div>${i.distancia_km != null ? Number(i.distancia_km).toLocaleString('pt-BR') + ' km' : '—'}</div>`)}
      <div class="label">Categoria</div>${cell(i => `<div>${escapeHtml(i.categoria)}</div>`)}
      <div class="label">Tipo</div>${cell(i => `<div>${escapeHtml(i.tipo || '—')}</div>`)}
      <div class="label">Grupo jurídico</div>${cell(i => `<div>${escapeHtml(i.grupo_natureza_juridica || '—')}</div>`)}
      <div class="label">Vínculo SUS</div>${cell(i => `<div>${susLabel(i.vinc_sus)}</div>`)}
      <div class="label">Município</div>${cell(i => `<div>${escapeHtml(i.municipio_nome || '—')}</div>`)}
      <div class="label">CNES</div>${cell(i => `<div>${escapeHtml(i.cnes || '—')}</div>`)}
    </div>
  `;
  openModal();
}

function showAbout() {
  sharedLocationRequest++;
  els.modalContent.innerHTML = `
    <p class="eyebrow">Sobre o projeto</p>
    <h2>GeoSaúde MG</h2>
    <div class="about-copy">
      <p>O GeoSaúde MG é uma prova de conceito de um sistema geográfico para explorar a distribuição e a proximidade de estabelecimentos de saúde em Minas Gerais.</p>
      <p><strong>Dados:</strong> limites municipais da malha municipal do IBGE fornecida ao projeto e estabelecimentos do Cadastro Nacional de Estabelecimentos de Saúde (CNES/OpenDataSUS). O mapa-base é do OpenStreetMap. A base local passou por filtragem de coordenadas, duplicidades e tipos sem atendimento presencial fixo; consultórios isolados permanecem disponíveis.</p>
      <p><strong>Cadastro:</strong> endereço, complemento, CEP e natureza jurídica vêm do CNES. O vínculo SUS vem do DATASUS (STMG2601.dbc, janeiro/2026), independentemente do grupo jurídico. Não garante atendimento imediato ou por especialidade. Pontos de coordenadas iguais são apresentados em uma lista de registros distintos.</p>
      <p><strong>População:</strong> estimativa do IBGE em 01/07/2026, integrada pelo código municipal. Os indicadores usam a base CNES filtrada de janeiro/2026.</p>
      <p><strong>Análises espaciais:</strong> proximidade por <code>ST_Distance</code>/<code>ST_DWithin</code>, associação ponto-polígono por <code>ST_Covers</code>, áreas de cobertura por <code>ST_Buffer</code> e índices espaciais GiST.</p>
      <p><strong>Autores:</strong> Luccas Vinicius e Thiago Ker.</p>
      <p>Projeto acadêmico desenvolvido para a disciplina CSI803 — Banco de Dados Geográficos, UFOP.</p>
    </div>
  `;
  openModal();
}

function openModal() { els.modalBackdrop.classList.remove('hidden'); }
function closeModal() { sharedLocationRequest++; els.modalBackdrop.classList.add('hidden'); }

function showMessage(message, error = false) {
  els.loadingToast.textContent = message;
  els.loadingToast.style.background = error ? '#9b3b2b' : '#17263c';
  els.loadingToast.classList.remove('hidden');
  setTimeout(() => {
    els.loadingToast.classList.add('hidden');
    els.loadingToast.style.background = '';
  }, 3500);
}

function selectMunicipalityOnMap(cdMun) {
  let target = null;
  municipalityLayer.eachLayer(layer => {
    if (layer.feature?.properties?.cd_mun === cdMun) target = layer;
  });
  if (target) map.fitBounds(target.getBounds(), { padding: [24, 24] });
}

let searchRequest = 0;
async function performSearch(q) {
  const requestId = ++searchRequest;
  if (q.trim().length < 2) {
    els.searchResults.classList.add('hidden');
    return;
  }
  try {
    const params = new URLSearchParams({q: q.trim()});
    if (els.susSelect.value) params.set('vinc_sus', els.susSelect.value);
    const results = await api(`/api/search?${params.toString()}`);
    if (requestId !== searchRequest || q.trim() !== els.globalSearch.value.trim()) return;
    if (!results.length) {
      els.searchResults.innerHTML = '<div class="search-result"><small>Nenhum estabelecimento encontrado.</small></div>';
    } else {
      els.searchResults.innerHTML = results.map((r, i) => `
        <div class="search-result" data-index="${i}">
          <strong>${escapeHtml(r.nome_fantasia)}</strong>
          <small>${escapeHtml(r.categoria)} · ${escapeHtml(r.municipio_nome)} · ${susLabel(r.vinc_sus)}</small>
        </div>
      `).join('');
      els.searchResults.querySelectorAll('.search-result[data-index]').forEach(el => {
        el.addEventListener('click', () => {
          const item = results[Number(el.dataset.index)];
          els.searchResults.classList.add('hidden');
          els.globalSearch.value = item.nome_fantasia;
          map.setView([item.latitude, item.longitude], 14);
          selectFacility(item);
        });
      });
    }
    els.searchResults.classList.remove('hidden');
  } catch (error) {
    console.error(error);
  }
}

function resetFilters() {
  els.municipalitySelect.value = '';
  els.categorySelect.value = 'Todos';
  els.legalGroupSelect.value = '';
  els.susSelect.value = '';
  els.searchResults.classList.add('hidden');
  searchRequest++;
  els.radiusSelect.value = '25';
  els.municipalityProfile.classList.add('hidden');
  state.currentMunicipalityFeature = null;
  loadVisibleFacilities(true);
  if (state.home) refreshNearest();
}

function wireEvents() {
  els.useLocationButton.addEventListener('click', () => {
    if (!navigator.geolocation) {
      showMessage('Geolocalização não é suportada neste navegador.', true);
      return;
    }
    els.useLocationButton.disabled = true;
    els.useLocationButton.textContent = 'Localizando…';
    navigator.geolocation.getCurrentPosition(
      pos => {
        setHome(pos.coords.latitude, pos.coords.longitude);
        els.useLocationButton.disabled = false;
        els.useLocationButton.textContent = 'Usar minha localização';
      },
      () => {
        showMessage('Não foi possível obter sua localização. Use “Marcar no mapa”.', true);
        els.useLocationButton.disabled = false;
        els.useLocationButton.textContent = 'Usar minha localização';
      },
      { enableHighAccuracy: true, timeout: 12000 }
    );
  });

  els.pickLocationButton.addEventListener('click', () => {
    state.pickHomeMode = !state.pickHomeMode;
    els.pickLocationButton.classList.toggle('active', state.pickHomeMode);
    els.pickLocationButton.textContent = state.pickHomeMode ? 'Clique no mapa…' : 'Marcar no mapa';
    map.getContainer().style.cursor = state.pickHomeMode ? 'crosshair' : '';
  });

  els.clearHomeButton.addEventListener('click', clearHome);
  els.resetFiltersButton.addEventListener('click', resetFilters);
  els.fitMgButton.addEventListener('click', () => map.fitBounds(MG_BOUNDS));

  els.thematicMetricSelect.addEventListener('change', () => {
    state.thematicMetric = els.thematicMetricSelect.value;
    if (!state.thematicEnabled) {
      state.thematicEnabled = true;
      els.toggleThemeButton.classList.add('active');
      document.getElementById('legend').classList.remove('hidden');
    }
    municipalityLayer.setStyle(municipalityStyle);
    updateThematicLegend();
  });

  els.toggleThemeButton.addEventListener('click', () => {
    state.thematicEnabled = !state.thematicEnabled;
    els.toggleThemeButton.classList.toggle('active', state.thematicEnabled);
    municipalityLayer.setStyle(municipalityStyle);
    document.getElementById('legend').classList.toggle('hidden', !state.thematicEnabled);
  });

  els.toggleFacilitiesButton.addEventListener('click', () => {
    state.facilitiesEnabled = !state.facilitiesEnabled;
    els.toggleFacilitiesButton.classList.toggle('active', state.facilitiesEnabled);
    if (state.facilitiesEnabled) {
      if (!map.hasLayer(facilityLayer)) facilityLayer.addTo(map);
      loadVisibleFacilities(true);
    } else {
      facilityRequest++;
      facilityLayer.clearLayers();
    }
  });

  els.municipalitySelect.addEventListener('change', async () => {
    const cd = els.municipalitySelect.value;
    if (cd) {
      selectMunicipalityOnMap(cd);
      await showMunicipalityProfile(cd);
    } else {
      els.municipalityProfile.classList.add('hidden');
    }
    await loadVisibleFacilities(true);
    if (state.home) await refreshNearest();
  });

  els.categorySelect.addEventListener('change', async () => {
    await loadVisibleFacilities(true);
    if (state.home) await refreshNearest();
  });
  els.legalGroupSelect.addEventListener('change', async () => {
    await loadVisibleFacilities(true);
    if (state.home) await refreshNearest();
  });
  els.susSelect.addEventListener('change', async () => {
    els.searchResults.classList.add('hidden');
    searchRequest++;
    await loadVisibleFacilities(true);
    if (state.home) await refreshNearest();
  });
  els.radiusSelect.addEventListener('change', () => { refreshNearest(); loadVisibleFacilities(true); });

  map.on('click', event => {
    if (!state.pickHomeMode) return;
    setHome(event.latlng.lat, event.latlng.lng);
    state.pickHomeMode = false;
    els.pickLocationButton.classList.remove('active');
    els.pickLocationButton.textContent = 'Marcar no mapa';
    map.getContainer().style.cursor = '';
  });

  const mapContainer = map.getContainer();
  mapContainer.addEventListener('mousemove', event => {
    lastPointer = { clientX: event.clientX, clientY: event.clientY };
    if (event.target.closest('.leaflet-control')) { lastPointer = null; clearMunicipalityHover(); return; }
    scheduleMunicipalityHover();
  });
  mapContainer.addEventListener('mouseleave', () => { lastPointer = null; clearMunicipalityHover(); });
  map.on('zoomstart movestart', () => {
    municipalityMapMoving = true;
    clearMunicipalityHover();
  });
  map.on('moveend zoomend', () => {
    municipalityMapMoving = false;
    scheduleMunicipalityHover();
    clearTimeout(state.mapMoveTimer);
    state.mapMoveTimer = setTimeout(() => loadVisibleFacilities(false), 280);
  });

  els.globalSearch.addEventListener('input', () => {
    clearTimeout(state.searchTimer);
    state.searchTimer = setTimeout(() => performSearch(els.globalSearch.value), 260);
  });
  els.globalSearch.addEventListener('focus', () => {
    if (els.globalSearch.value.trim().length >= 2) performSearch(els.globalSearch.value);
  });
  document.addEventListener('click', event => {
    if (!event.target.closest('.global-search')) els.searchResults.classList.add('hidden');
  });

  els.closeDetailButton.addEventListener('click', () => els.detailDrawer.classList.add('hidden'));
  els.aboutButton.addEventListener('click', showAbout);
  els.compareTopButton.addEventListener('click', showComparison);
  els.closeModalButton.addEventListener('click', closeModal);
  els.modalBackdrop.addEventListener('click', event => {
    if (event.target === els.modalBackdrop) closeModal();
  });
}

initialize();
