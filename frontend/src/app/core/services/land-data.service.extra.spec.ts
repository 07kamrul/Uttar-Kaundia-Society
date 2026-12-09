import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';
import { environment } from '../../../environments/environment';
import { LandDataService, type LandFeatureCollection } from './land-data.service';

const LAND = `${environment.apiBaseUrl}/land`;
const COLLECTION: LandFeatureCollection = { type: 'FeatureCollection', count: 0, features: [] };

describe('LandDataService lookups and cache limits', () => {
  let http: HttpTestingController;
  let service: LandDataService;

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
    service = TestBed.inject(LandDataService);
  });
  afterEach(() => http.verify());

  it('dagDetails() GETs the encoded survey/sheet/dag path and returns the body unchanged', () => {
    let out: unknown;
    const body = {
      survey: 'RS',
      sheet: '1',
      dag: '12',
      khatians: [],
      total_land: { value: 5, unit: 'sotok' },
    };
    service.dagDetails('R S', 'a/b', '12ক').subscribe((v) => (out = v));
    const req = http.expectOne(
      `${LAND}/dag/${encodeURIComponent('R S')}/${encodeURIComponent('a/b')}/${encodeURIComponent('12ক')}`,
    );
    expect(req.request.method).toBe('GET');
    req.flush(body);
    expect(out).toEqual(body);
  });

  it('dagDetails() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.dagDetails('RS', '1', '99').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${LAND}/dag/RS/1/99`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('lookupDag() GETs the lookup URL with an encoded dag number', () => {
    let out: unknown;
    service.lookupDag('cs', '12/3').subscribe((v) => (out = v));
    const req = http.expectOne(`${LAND}/dag/cs/lookup/${encodeURIComponent('12/3')}`);
    expect(req.request.method).toBe('GET');
    req.flush(COLLECTION);
    expect(out).toEqual(COLLECTION);
  });

  it('lookupRsPlot() GETs the masterplan lookup URL with an encoded plot number', () => {
    let out: unknown;
    service.lookupRsPlot('P 7').subscribe((v) => (out = v));
    const req = http.expectOne(`${LAND}/masterplan/lookup/${encodeURIComponent('P 7')}`);
    expect(req.request.method).toBe('GET');
    req.flush(COLLECTION);
    expect(out).toEqual(COLLECTION);
  });

  it('lookupRsPlot() propagates a 404 error', () => {
    let err: { status?: number } = {};
    service.lookupRsPlot('x').subscribe({ error: (e) => (err = e) });
    http
      .expectOne(`${LAND}/masterplan/lookup/x`)
      .flush({ detail: 'nf' }, { status: 404, statusText: 'Not Found' });
    expect(err.status).toBe(404);
  });

  it('evicts the oldest layer once more than four distinct layers are cached', () => {
    for (const bbox of ['b1', 'b2', 'b3', 'b4', 'b5']) {
      service.dagsInBbox(bbox).subscribe();
      http
        .expectOne((r) => r.url === `${LAND}/dags` && r.params.get('bbox') === bbox)
        .flush(COLLECTION);
    }
    // b2..b5 are still cached
    service.dagsInBbox('b5').subscribe();
    http.expectNone((r) => r.url === `${LAND}/dags`);
    // b1 was evicted and is fetched again
    service.dagsInBbox('b1').subscribe();
    http
      .expectOne((r) => r.url === `${LAND}/dags` && r.params.get('bbox') === 'b1')
      .flush(COLLECTION);
  });
});
