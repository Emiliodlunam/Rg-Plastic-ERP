// src/api/currencyService.js
import axios from 'axios';

// Configuración de APIs de respaldo
const EXCHANGE_APIS = [
  {
    name: 'exchangerate-api',
    url: 'https://api.exchangerate-api.com/v4/latest/USD',
    extractRate: (data) => data.rates.MXN
  },
  {
    name: 'currencyapi',
    url: 'https://api.currencyapi.com/v3/latest?apikey=cur_live_demo&base_currency=USD&currencies=MXN',
    extractRate: (data) => data.data.MXN.value
  }
];

// Sistema de caché
let cachedRate = null;
let lastFetch = null;
const CACHE_DURATION = 1000 * 60 * 60; // 1 hora en milisegundos

/**
 * Obtiene el tipo de cambio USD → MXN con sistema de caché y respaldo.
 * @returns {Promise<number>} El tipo de cambio actual.
 */
export const getExchangeRate = async () => {
  // 1. Verificar si tenemos un valor en caché válido
  if (cachedRate && lastFetch && (Date.now() - lastFetch < CACHE_DURATION)) {
    console.log('💰 Usando tipo de cambio en caché:', cachedRate);
    return cachedRate;
  }

  // 2. Intentar con cada API hasta que una funcione
  for (const apiConfig of EXCHANGE_APIS) {
    try {
      console.log(`🌐 Consultando ${apiConfig.name}...`);
      const response = await axios.get(apiConfig.url, { timeout: 5000 });
      const rate = apiConfig.extractRate(response.data);
      
      if (!rate || isNaN(rate)) {
        throw new Error('Tasa inválida recibida');
      }
      
      // Validar que la tasa esté en un rango razonable (prevenir datos corruptos)
      if (rate < 10 || rate > 30) {
        throw new Error(`Tasa fuera de rango: ${rate}`);
      }
      
      // Actualizar caché
      cachedRate = parseFloat(rate.toFixed(4));
      lastFetch = Date.now();
      
      console.log(`✅ Tipo de cambio obtenido de ${apiConfig.name}:`, cachedRate);
      return cachedRate;
      
    } catch (error) {
      console.warn(`⚠️ ${apiConfig.name} falló:`, error.message);
      continue; // Intentar con la siguiente API
    }
  }
  
  // 3. Si todas las APIs fallan, usar tasa de respaldo
  console.error('❌ Todas las APIs de conversión fallaron. Usando tasa de respaldo.');
  const fallbackRate = 17.00;
  
  // Guardar en caché pero con menor duración
  cachedRate = fallbackRate;
  lastFetch = Date.now() - (CACHE_DURATION * 0.9); // Solo válido por 6 minutos
  
  return fallbackRate;
};

/**
 * Convierte un monto de USD a MXN.
 * @param {number} amountUSD - Monto en dólares.
 * @returns {Promise<number>} Monto en pesos mexicanos.
 */
export const convertUSDtoMXN = async (amountUSD) => {
  const rate = await getExchangeRate();
  return parseFloat((parseFloat(amountUSD) * rate).toFixed(2));
};

/**
 * Convierte un monto de MXN a USD.
 * @param {number} amountMXN - Monto en pesos mexicanos.
 * @returns {Promise<number>} Monto en dólares.
 */
export const convertMXNtoUSD = async (amountMXN) => {
  const rate = await getExchangeRate();
  return parseFloat((parseFloat(amountMXN) / rate).toFixed(2));
};

/**
 * Formatea un monto en pesos mexicanos.
 * @param {number} amount - Monto a formatear.
 * @returns {string} Monto formateado.
 */
export const formatMXN = (amount) => {
  return new Intl.NumberFormat('es-MX', {
    style: 'currency',
    currency: 'MXN',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }).format(amount);
};

/**
 * Formatea un monto en dólares estadounidenses.
 * @param {number} amount - Monto a formatear.
 * @returns {string} Monto formateado.
 */
export const formatUSD = (amount) => {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  }).format(amount);
};