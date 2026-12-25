import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Pool } from 'pg';

/**
 * Idempotent development & reference seed script.
 * Non-negotiable rule (SPEC.md §0 rule 1):
 *   EVERY vehicle spec, operator, station, EVSE, connector, and tariff fixture
 *   is explicitly tagged source_type = 'DEV_SEED_UNVERIFIED'.
 *   NEVER present seed records as live or verified stations.
 */
export async function seedDatabase(databaseUrl: string): Promise<void> {
  const pool = new Pool({ connectionString: databaseUrl });
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    // 1. Roles
    for (const [name, desc] of [
      ['USER', 'Standard EV driver account'],
      ['MODERATOR', 'Community report moderator'],
      ['ADMIN', 'Platform operations administrator'],
      ['SUPER_ADMIN', 'Full platform administrator'],
    ] as const) {
      await client.query(
        `INSERT INTO roles (name, description) VALUES ($1, $2) ON CONFLICT (name) DO NOTHING`,
        [name, desc],
      );
    }

    // 2. Permissions
    const perms = [
      'admin:dashboard:read',
      'admin:stations:write',
      'admin:stations:merge',
      'admin:vehicles:write',
      'admin:operators:write',
      'admin:reports:moderate',
      'admin:integrations:manage',
      'admin:audit:read',
    ];
    for (const code of perms) {
      await client.query(
        `INSERT INTO permissions (code, description) VALUES ($1, $2) ON CONFLICT (code) DO NOTHING`,
        [code, code],
      );
    }

    // 3. Connector Standards (BATTERY_SWAP intentionally excluded — it is a ServiceType!)
    const connectors = [
      ['CCS2', 'CCS2 (Combined Charging System 2)', 'IEC 62196-3 / IS 17017', ['DC'], 'Primary 4W DC fast-charging standard in India'],
      ['TYPE_2_AC', 'Type 2 AC (Mennekes)', 'IEC 62196-2 / IS 17017', ['AC'], 'Primary 4W AC destination/home charging standard'],
      ['CHADEMO', 'CHAdeMO', 'IEC 62196-3', ['DC'], 'Legacy DC fast standard'],
      ['GB_T_DC', 'GB/T DC', 'GB/T 20234.3', ['DC'], 'Legacy fleet/commercial DC standard'],
      ['BHARAT_AC_001', 'Bharat AC-001', 'IS 17017', ['AC'], '3.3 kW x 3 AC industrial socket standard'],
      ['BHARAT_DC_001', 'Bharat DC-001', 'IS 17017', ['DC'], 'Low-voltage (48–72V) DC standard'],
      ['LECCS', 'LECCS (Light Electric Combined Charging System)', 'IS 17017 (Part 2 / Sec 7) [verify edition]', ['AC', 'DC'], 'India open combined AC/DC standard for 2W/3W'],
      ['IS_1293_16A_3PIN', 'IS 1293 16A 3-Pin Socket', 'IS 1293', ['AC'], 'Standard domestic/utility socket; usually requires portable charger'],
      ['PROPRIETARY_OEM', 'Proprietary OEM Connector', null, ['AC', 'DC'], 'Brand-specific connector; access/adapter restricted'],
    ] as const;

    for (const [code, name, ref, modes, notes] of connectors) {
      await client.query(
        `INSERT INTO connector_standards (code, display_name, standard_ref, supported_modes, notes)
         VALUES ($1, $2, $3, $4::charging_mode[], $5)
         ON CONFLICT (code) DO NOTHING`,
        [code, name, ref, modes, notes],
      );
    }

    // 4. Pilot Regions (hypotheses only; never imply live coverage)
    const regions = [
      ['jaipur', 'Jaipur', 'CITY', 'Pilot hypothesis city — verify coverage via field audit'],
      ['kota', 'Kota', 'CITY', 'Pilot hypothesis city — verify coverage via field audit'],
      ['jaipur-kota-corridor', 'Jaipur–Kota Corridor (NH 52)', 'CORRIDOR', 'Regional highway hypothesis corridor'],
      ['delhi-ncr', 'Delhi NCR', 'METRO', 'Metro pilot hypothesis — sub-region skew noted'],
      ['rajasthan-rest', 'Rest of Rajasthan', 'STATE', 'Statewide expansion hypothesis'],
    ] as const;
    for (const [slug, name, type, notes] of regions) {
      await client.query(
        `INSERT INTO pilot_regions (slug, name, region_type, notes)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (slug) DO NOTHING`,
        [slug, name, type, notes],
      );
    }

    // 5. Vehicle fixtures listed in SPEC.md §6 (ALL UNVERIFIED until checked against OEM docs!)
    const vehicleFixtures: Array<{
      make: string;
      makeSlug: string;
      model: string;
      modelSlug: string;
      variant: string;
      variantSlug: string;
      year: number;
      category: 'TWO_WHEELER' | 'THREE_WHEELER' | 'FOUR_WHEELER' | 'COMMERCIAL';
      serviceType: 'PLUG_IN' | 'BATTERY_SWAP';
      ac: boolean;
      dc: boolean;
      connectors: Array<{ code: string; mode: 'AC' | 'DC'; kw: number; portable?: boolean }>;
    }> = [
      { make: 'Tata Motors', makeSlug: 'tata-motors', model: 'Nexon EV', modelSlug: 'nexon-ev', variant: 'Long Range (UNVERIFIED fixture)', variantSlug: 'lr-fixture', year: 2025, category: 'FOUR_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'CCS2', mode: 'DC', kw: 50 }, { code: 'TYPE_2_AC', mode: 'AC', kw: 7.2 }] },
      { make: 'Tata Motors', makeSlug: 'tata-motors', model: 'Tiago EV', modelSlug: 'tiago-ev', variant: 'LR XT (UNVERIFIED fixture)', variantSlug: 'lr-xt-fixture', year: 2025, category: 'FOUR_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'CCS2', mode: 'DC', kw: 25 }, { code: 'TYPE_2_AC', mode: 'AC', kw: 3.3 }] },
      { make: 'MG Motor', makeSlug: 'mg-motor', model: 'ZS EV', modelSlug: 'zs-ev', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'FOUR_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'CCS2', mode: 'DC', kw: 50 }, { code: 'TYPE_2_AC', mode: 'AC', kw: 7.4 }] },
      { make: 'Mahindra', makeSlug: 'mahindra', model: 'XUV400', modelSlug: 'xuv400', variant: 'EL Pro (UNVERIFIED fixture)', variantSlug: 'el-pro-fixture', year: 2025, category: 'FOUR_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'CCS2', mode: 'DC', kw: 50 }, { code: 'TYPE_2_AC', mode: 'AC', kw: 7.2 }] },
      { make: 'Hyundai', makeSlug: 'hyundai', model: 'Kona Electric', modelSlug: 'kona-electric', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2024, category: 'FOUR_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'CCS2', mode: 'DC', kw: 50 }, { code: 'TYPE_2_AC', mode: 'AC', kw: 7.2 }] },
      { make: 'Ather Energy', makeSlug: 'ather-energy', model: 'Ather 450X', modelSlug: 'ather-450x', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'TWO_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'LECCS', mode: 'DC', kw: 1.5 }, { code: 'LECCS', mode: 'AC', kw: 0.7 }] },
      { make: 'Ather Energy', makeSlug: 'ather-energy', model: 'Ather Rizta', modelSlug: 'ather-rizta', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'TWO_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'LECCS', mode: 'DC', kw: 1.5 }] },
      { make: 'TVS Motor', makeSlug: 'tvs-motor', model: 'iQube', modelSlug: 'iqube', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'TWO_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: false, connectors: [{ code: 'IS_1293_16A_3PIN', mode: 'AC', kw: 0.95, portable: true }] },
      { make: 'Bajaj Auto', makeSlug: 'bajaj-auto', model: 'Chetak', modelSlug: 'chetak', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'TWO_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: false, connectors: [{ code: 'IS_1293_16A_3PIN', mode: 'AC', kw: 0.8, portable: true }] },
      { make: 'Ola Electric', makeSlug: 'ola-electric', model: 'Ola S1', modelSlug: 'ola-s1', variant: 'Standard (UNVERIFIED fixture)', variantSlug: 'std-fixture', year: 2025, category: 'TWO_WHEELER', serviceType: 'PLUG_IN', ac: true, dc: true, connectors: [{ code: 'PROPRIETARY_OEM', mode: 'DC', kw: 3.0 }, { code: 'IS_1293_16A_3PIN', mode: 'AC', kw: 0.75, portable: true }] },
    ];

    for (const v of vehicleFixtures) {
      const mRes = await client.query<{ id: string }>(
        `INSERT INTO manufacturers (slug, name, country_code) VALUES ($1, $2, 'IN')
         ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
        [v.makeSlug, v.make],
      );
      const makeId = mRes.rows[0]!.id;

      const modRes = await client.query<{ id: string }>(
        `INSERT INTO vehicle_models (manufacturer_id, slug, name, category)
         VALUES ($1, $2, $3, $4::vehicle_category)
         ON CONFLICT (manufacturer_id, slug) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
        [makeId, v.modelSlug, v.model, v.category],
      );
      const modelId = modRes.rows[0]!.id;

      const varRes = await client.query<{ id: string }>(
        `INSERT INTO vehicle_variants (model_id, slug, name, model_year)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (model_id, slug, model_year) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
        [modelId, v.variantSlug, v.variant, v.year],
      );
      const variantId = varRes.rows[0]!.id;

      const vehRes = await client.query<{ id: string }>(
        `INSERT INTO vehicles (
          variant_id, category, service_type, ac_supported, dc_supported,
          max_ac_kw, max_dc_kw, source_type, source_name, spec_status, freshness_status
        ) VALUES ($1, $2::vehicle_category, $3::charging_service_type, $4, $5, $6, $7, 'DEV_SEED_UNVERIFIED', 'SPEC_FIXTURE_UNVERIFIED', 'UNVERIFIED', 'UNVERIFIED')
        ON CONFLICT (variant_id) DO NOTHING RETURNING id`,
        [
          variantId,
          v.category,
          v.serviceType,
          v.ac,
          v.dc,
          v.connectors.find((c) => c.mode === 'AC')?.kw ?? null,
          v.connectors.find((c) => c.mode === 'DC')?.kw ?? null,
        ],
      );

      if (vehRes.rows[0]) {
        const vehicleId = vehRes.rows[0].id;
        for (const c of v.connectors) {
          const csRes = await client.query<{ id: string }>(
            `SELECT id FROM connector_standards WHERE code = $1::connector_standard_code`,
            [c.code],
          );
          if (csRes.rows[0]) {
            await client.query(
              `INSERT INTO vehicle_connectors (vehicle_id, connector_standard_id, mode, max_power_kw, requires_portable_charger)
               VALUES ($1, $2, $3::charging_mode, $4, $5)
               ON CONFLICT DO NOTHING`,
              [vehicleId, csRes.rows[0].id, c.mode, c.kw, Boolean(c.portable)],
            );
          }
        }
      }
    }

    // 6. Sandbox Operator (clearly labelled sandbox)
    const opRes = await client.query<{ id: string }>(
      `INSERT INTO operators (provider_key, name, is_sandbox, protocol)
       VALUES ('sandbox_ocpi', 'SANDBOX Demo CPO (Unverified Dev Fixture)', true, 'OCPI_2.2.1_MOCK')
       ON CONFLICT (provider_key) DO UPDATE SET name = EXCLUDED.name RETURNING id`,
    );
    const opId = opRes.rows[0]!.id;
    await client.query(
      `INSERT INTO integration_settings (operator_id, polling_interval_seconds, rate_limit_rpm, raw_payload_storage_allowed, enabled)
       VALUES ($1, 300, 60, false, true) ON CONFLICT (operator_id) DO NOTHING`,
      [opId],
    );
    await client.query(
      `INSERT INTO provider_health (operator_id, circuit_state) VALUES ($1, 'CLOSED') ON CONFLICT (operator_id) DO NOTHING`,
      [opId],
    );

    // 7. Minimal DEV_SEED_UNVERIFIED stations ONLY (never real/verified claims!)
    const seedStations = [
      {
        ext: 'SBX-JPR-001',
        name: '[DEV_SEED_UNVERIFIED] Sample Jaipur DC Hub',
        address: 'Synthetic Dev Fixture Location — Not a Real Station',
        city: 'Jaipur',
        state: 'Rajasthan',
        lat: 26.9124,
        lng: 75.7873,
        serviceType: 'PLUG_IN',
        access: 'PUBLIC',
        region: 'jaipur',
        conn: 'CCS2',
        mode: 'DC',
        kw: 60,
        status: 'UNKNOWN',
        price: 18.0,
      },
      {
        ext: 'SBX-JPR-002',
        name: '[DEV_SEED_UNVERIFIED] Sample Jaipur 2W LECCS Point',
        address: 'Synthetic Dev Fixture Location — Not a Real Station',
        city: 'Jaipur',
        state: 'Rajasthan',
        lat: 26.9050,
        lng: 75.7410,
        serviceType: 'PLUG_IN',
        access: 'SEMI_PUBLIC',
        region: 'jaipur',
        conn: 'LECCS',
        mode: 'DC',
        kw: 3.3,
        status: 'AVAILABLE',
        price: 14.0,
      },
      {
        ext: 'SBX-KOT-001',
        name: '[DEV_SEED_UNVERIFIED] Sample Kota Highway Fast Point',
        address: 'Synthetic Dev Fixture Location — Not a Real Station',
        city: 'Kota',
        state: 'Rajasthan',
        lat: 25.2138,
        lng: 75.8648,
        serviceType: 'PLUG_IN',
        access: 'PUBLIC',
        region: 'kota',
        conn: 'CCS2',
        mode: 'DC',
        kw: 30,
        status: 'UNKNOWN',
        price: 19.5,
      },
      {
        ext: 'SBX-DEL-001',
        name: '[DEV_SEED_UNVERIFIED] Sample Delhi Battery Swap Fixture',
        address: 'Synthetic Dev Fixture Location — Not a Real Station',
        city: 'New Delhi',
        state: 'Delhi',
        lat: 28.6139,
        lng: 77.2090,
        serviceType: 'BATTERY_SWAP',
        access: 'FLEET_ONLY',
        region: 'delhi-ncr',
        conn: null,
        mode: null,
        kw: null,
        status: 'UNKNOWN',
        price: 0,
      },
    ];

    for (const s of seedStations) {
      const existing = await client.query<{ station_id: string }>(
        `SELECT m.station_id FROM station_provider_mappings m
         JOIN provider_locations pl ON pl.id = m.provider_location_id
         WHERE pl.provider_id = $1 AND pl.external_id = $2`,
        [opId, s.ext],
      );
      if (existing.rowCount) continue;

      const regRes = await client.query<{ id: string }>(`SELECT id FROM pilot_regions WHERE slug = $1`, [s.region]);
      const stRes = await client.query<{ id: string }>(
        `INSERT INTO charging_stations (
          operator_id, pilot_region_id, name, address, city, state,
          latitude, longitude, location, service_type, access_type,
          source_type, source_name, freshness_status, qualitative_reliability, swap_network_key
        ) VALUES (
          $1, $2, $3, $4, $5, $6,
          $7, $8, ST_SetSRID(ST_MakePoint($8, $7), 4326)::geography,
          $9::charging_service_type, $10::access_type,
          'DEV_SEED_UNVERIFIED', 'DEV_SEED_UNVERIFIED', 'UNVERIFIED', 'UNVERIFIED_NEW',
          $11
        ) RETURNING id`,
        [
          opId,
          regRes.rows[0]?.id ?? null,
          s.name,
          s.address,
          s.city,
          s.state,
          s.lat,
          s.lng,
          s.serviceType,
          s.access,
          s.serviceType === 'BATTERY_SWAP' ? 'SANDBOX_SWAP_NET' : null,
        ],
      );
      const stationId = stRes.rows[0]!.id;

      const plRes = await client.query<{ id: string }>(
        `INSERT INTO provider_locations (
          provider_id, external_id, name, address, city,
          latitude, longitude, location, source_type, source_name, freshness_status
        ) VALUES (
          $1, $2, $3, $4, $5,
          $6, $7, ST_SetSRID(ST_MakePoint($7, $6), 4326)::geography,
          'DEV_SEED_UNVERIFIED', 'DEV_SEED_UNVERIFIED', 'UNVERIFIED'
        ) RETURNING id`,
        [opId, s.ext, s.name, s.address, s.city, s.lat, s.lng],
      );
      await client.query(
        `INSERT INTO station_provider_mappings (station_id, provider_location_id, confidence)
         VALUES ($1, $2, 'EXACT')`,
        [stationId, plRes.rows[0]!.id],
      );

      const evseRes = await client.query<{ id: string }>(
        `INSERT INTO evses (station_id, evse_uid, external_id, service_type)
         VALUES ($1, $2, $3, $4::charging_service_type) RETURNING id`,
        [stationId, `${s.ext}-EVSE-1`, `${s.ext}-E1`, s.serviceType],
      );
      const evseId = evseRes.rows[0]!.id;

      await client.query(
        `INSERT INTO availability_current (evse_id, status, original_status, source_type, source_name, freshness_status)
         VALUES ($1, $2::availability_status, NULL, 'DEV_SEED_UNVERIFIED', 'DEV_SEED_UNVERIFIED', 'UNVERIFIED')`,
        [evseId, s.status],
      );

      if (s.conn && s.mode && s.kw) {
        const csRes = await client.query<{ id: string }>(
          `SELECT id FROM connector_standards WHERE code = $1::connector_standard_code`,
          [s.conn],
        );
        const connRes = await client.query<{ id: string }>(
          `INSERT INTO connectors (evse_id, connector_standard_id, external_id, mode, max_power_kw, source_type, source_name, freshness_status)
           VALUES ($1, $2, $3, $4::charging_mode, $5, 'DEV_SEED_UNVERIFIED', 'DEV_SEED_UNVERIFIED', 'UNVERIFIED') RETURNING id`,
          [evseId, csRes.rows[0]!.id, `${s.ext}-C1`, s.mode, s.kw],
        );
        if (s.price > 0) {
          const tRes = await client.query<{ id: string }>(
            `INSERT INTO tariffs (operator_id, external_id, station_id, connector_id, currency, source_type, source_name, freshness_status)
             VALUES ($1, $2, $3, $4, 'INR', 'DEV_SEED_UNVERIFIED', 'DEV_SEED_UNVERIFIED', 'UNVERIFIED') RETURNING id`,
            [opId, `${s.ext}-TARIFF`, stationId, connRes.rows[0]!.id],
          );
          await client.query(
            `INSERT INTO tariff_components (tariff_id, component_type, price, step_size) VALUES ($1, 'ENERGY', $2, 1)`,
            [tRes.rows[0]!.id, s.price],
          );
        }
      }
    }

    await client.query('COMMIT');
    console.log('Seed completed cleanly (all fixtures tagged DEV_SEED_UNVERIFIED).');
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
    await pool.end();
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const url = process.env.DATABASE_URL;
  if (!url) {
    console.error('DATABASE_URL is required');
    process.exit(1);
  }
  seedDatabase(url).catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
