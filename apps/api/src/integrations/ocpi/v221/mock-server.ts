import http from 'node:http';

export const SANDBOX_OCPI_TOKEN = 'sandbox-ocpi-v221-token';

/**
 * Labelled SANDBOX OCPI 2.2.1 Mock Server (SPEC.md §6).
 * Supports V1 modules ONLY: versions, credentials, locations, tariffs.
 * NO OCPP server. Uses OCPI 2.2.1 Base64 Authorization header: "Token <base64>".
 */
export function createOcpiMockServer(port = 0): Promise<{
  server: http.Server;
  baseUrl: string;
  close: () => Promise<void>;
}> {
  const expectedHeader = `Token ${Buffer.from(SANDBOX_OCPI_TOKEN).toString('base64')}`;

  const server = http.createServer((req, res) => {
    const auth = req.headers.authorization;
    const url = (req.url ?? '/').split('?')[0];

    res.setHeader('Content-Type', 'application/json');
    if (auth !== expectedHeader) {
      res.writeHead(401);
      res.end(JSON.stringify({ status_code: 2001, status_message: 'Invalid OCPI Token', timestamp: new Date().toISOString() }));
      return;
    }

    if (url === '/ocpi/versions') {
      res.writeHead(200);
      res.end(
        JSON.stringify({
          status_code: 1000,
          status_message: 'Success',
          timestamp: new Date().toISOString(),
          data: [{ version: '2.2.1', url: `http://127.0.0.1:${(server.address() as { port: number }).port}/ocpi/2.2.1` }],
        }),
      );
      return;
    }

    if (url === '/ocpi/2.2.1/credentials') {
      res.writeHead(200);
      res.end(
        JSON.stringify({
          status_code: 1000,
          status_message: 'Success',
          timestamp: new Date().toISOString(),
          data: {
            token: SANDBOX_OCPI_TOKEN,
            roles: [{ role: 'CPO', country_code: 'IN', party_id: 'SBX', business_details: { name: 'SANDBOX Demo CPO' } }],
          },
        }),
      );
      return;
    }

    if (url === '/ocpi/2.2.1/locations') {
      res.writeHead(200);
      res.end(
        JSON.stringify({
          status_code: 1000,
          status_message: 'Success',
          timestamp: new Date().toISOString(),
          data: [
            {
              id: 'OCPI-SBX-LOC-1',
              name: '[OCPI_SANDBOX] Demo Station Jaipur',
              address: 'Synthetic OCPI Mock Address',
              city: 'Jaipur',
              state: 'Rajasthan',
              coordinates: { latitude: '26.9150', longitude: '75.7900' },
              last_updated: new Date().toISOString(),
              evses: [
                {
                  uid: 'OCPI-SBX-EVSE-1',
                  status: 'AVAILABLE',
                  last_updated: new Date().toISOString(),
                  connectors: [
                    {
                      id: 'C1',
                      standard: 'IEC_62196_T2_COMBO',
                      power_type: 'DC',
                      max_electric_power: 60000,
                      max_voltage: 500,
                      tariff_ids: ['T-SBX-1'],
                    },
                  ],
                },
              ],
            },
          ],
        }),
      );
      return;
    }

    if (url === '/ocpi/2.2.1/tariffs') {
      res.writeHead(200);
      res.end(
        JSON.stringify({
          status_code: 1000,
          status_message: 'Success',
          timestamp: new Date().toISOString(),
          data: [
            {
              id: 'T-SBX-1',
              currency: 'INR',
              elements: [{ price_components: [{ type: 'ENERGY', price: 18.5, step_size: 1 }] }],
              last_updated: new Date().toISOString(),
            },
          ],
        }),
      );
      return;
    }

    res.writeHead(404);
    res.end(JSON.stringify({ status_code: 2003, status_message: 'Not found', timestamp: new Date().toISOString() }));
  });

  return new Promise((resolve, reject) => {
    server.on('error', reject);
    server.listen(port, '127.0.0.1', () => {
      const addr = server.address() as { port: number };
      resolve({
        server,
        baseUrl: `http://127.0.0.1:${addr.port}`,
        close: () => new Promise<void>((resClose, rejClose) => server.close((e) => (e ? rejClose(e) : resClose()))),
      });
    });
  });
}
