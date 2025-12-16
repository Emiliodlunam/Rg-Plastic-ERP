// src/api/__tests__/currencyService.test.js
import { formatMXN, formatUSD } from '../currencyService';

// Mock de axios ANTES de importar el módulo que lo usa
jest.mock('axios');

describe('Currency Service', () => {
  
  // Tests de formateo - estos no dependen del caché
  describe('formatMXN', () => {
    it('debe formatear correctamente un monto en pesos', () => {
      const result = formatMXN(1234.56);
      expect(result).toContain('1,234.56');
    });

    it('debe manejar montos enteros', () => {
      const result = formatMXN(1000);
      expect(result).toContain('1,000.00');
    });

    it('debe manejar montos decimales', () => {
      const result = formatMXN(99.99);
      expect(result).toContain('99.99');
    });

    it('debe manejar cero', () => {
      const result = formatMXN(0);
      expect(result).toContain('0.00');
    });

    it('debe manejar montos negativos', () => {
      const result = formatMXN(-500);
      expect(result).toContain('500.00');
    });
  });

  describe('formatUSD', () => {
    it('debe formatear correctamente un monto en dólares', () => {
      const result = formatUSD(1234.56);
      expect(result).toContain('$');
      expect(result).toContain('1,234.56');
    });

    it('debe usar el símbolo de dólar', () => {
      const result = formatUSD(100);
      expect(result).toMatch(/\$.*100/);
    });

    it('debe manejar decimales correctamente', () => {
      const result = formatUSD(50.5);
      expect(result).toContain('50.50');
    });
  });

  // Tests que requieren resetear el módulo para limpiar caché
  describe('getExchangeRate', () => {
    let axios;
    let getExchangeRate;
    let convertUSDtoMXN;
    let convertMXNtoUSD;

    beforeEach(() => {
      // Resetear módulos para limpiar el caché del servicio
      jest.resetModules();
      jest.clearAllMocks();
      
      // Re-importar después del reset
      axios = require('axios').default;
      const currencyService = require('../currencyService');
      getExchangeRate = currencyService.getExchangeRate;
      convertUSDtoMXN = currencyService.convertUSDtoMXN;
      convertMXNtoUSD = currencyService.convertMXNtoUSD;
    });

    it('debe obtener el tipo de cambio de la API primaria', async () => {
      axios.get.mockResolvedValueOnce({
        data: { rates: { MXN: 17.50 } }
      });

      const rate = await getExchangeRate();

      expect(rate).toBe(17.5);
      expect(axios.get).toHaveBeenCalledTimes(1);
    });

    it('debe intentar con API de respaldo si la primaria falla', async () => {
      axios.get
        .mockRejectedValueOnce(new Error('API timeout'))
        .mockResolvedValueOnce({
          data: { data: { MXN: { value: 17.80 } } }
        });

      const rate = await getExchangeRate();

      expect(rate).toBe(17.8);
      expect(axios.get).toHaveBeenCalledTimes(2);
    });

    it('debe usar tasa de respaldo si todas las APIs fallan', async () => {
      axios.get.mockRejectedValue(new Error('Network error'));

      const rate = await getExchangeRate();

      expect(rate).toBe(17.00);
    });

    it('debe validar que la tasa esté en rango razonable', async () => {
      axios.get
        .mockResolvedValueOnce({ data: { rates: { MXN: 100 } } })
        .mockResolvedValueOnce({ data: { data: { MXN: { value: 17.50 } } } });

      const rate = await getExchangeRate();

      expect(rate).toBe(17.5);
      expect(axios.get).toHaveBeenCalledTimes(2);
    });

    it('debe rechazar tasas NaN', async () => {
      axios.get
        .mockResolvedValueOnce({ data: { rates: { MXN: NaN } } })
        .mockResolvedValueOnce({ data: { data: { MXN: { value: 18.00 } } } });

      const rate = await getExchangeRate();

      expect(rate).toBe(18.0);
    });
  });

  describe('convertUSDtoMXN', () => {
    let axios;
    let convertUSDtoMXN;

    beforeEach(() => {
      jest.resetModules();
      jest.clearAllMocks();
      
      axios = require('axios').default;
      axios.get.mockResolvedValue({
        data: { rates: { MXN: 20.00 } }
      });
      
      const currencyService = require('../currencyService');
      convertUSDtoMXN = currencyService.convertUSDtoMXN;
    });

    it('debe convertir USD a MXN correctamente', async () => {
      const result = await convertUSDtoMXN(100);
      expect(result).toBe(2000.00);
    });

    it('debe manejar decimales', async () => {
      const result = await convertUSDtoMXN(50.50);
      expect(result).toBe(1010.00);
    });

    it('debe manejar cero', async () => {
      const result = await convertUSDtoMXN(0);
      expect(result).toBe(0);
    });

    it('debe redondear a 2 decimales', async () => {
      const result = await convertUSDtoMXN(33.33);
      expect(result).toBe(666.60);
    });
  });

  describe('convertMXNtoUSD', () => {
    let axios;
    let convertMXNtoUSD;

    beforeEach(() => {
      jest.resetModules();
      jest.clearAllMocks();
      
      axios = require('axios').default;
      axios.get.mockResolvedValue({
        data: { rates: { MXN: 20.00 } }
      });
      
      const currencyService = require('../currencyService');
      convertMXNtoUSD = currencyService.convertMXNtoUSD;
    });

    it('debe convertir MXN a USD correctamente', async () => {
      const result = await convertMXNtoUSD(2000);
      expect(result).toBe(100.00);
    });

    it('debe manejar decimales', async () => {
      const result = await convertMXNtoUSD(500);
      expect(result).toBe(25.00);
    });

    it('debe redondear a 2 decimales', async () => {
      const result = await convertMXNtoUSD(333);
      expect(result).toBe(16.65);
    });
  });
});
