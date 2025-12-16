// src/components/common/ExchangeRateWidget.jsx
import React, { useState, useEffect } from 'react';
import { Box, Paper, Typography, IconButton, Tooltip, CircularProgress, Chip } from '@mui/material';
import { Refresh, TrendingUp, TrendingDown } from '@mui/icons-material';
import { getExchangeRate, formatMXN } from '../../api/currencyService';

const ExchangeRateWidget = () => {
  const [rate, setRate] = useState(null);
  const [loading, setLoading] = useState(false);
  const [lastUpdate, setLastUpdate] = useState(null);
  const [previousRate, setPreviousRate] = useState(null);

  const fetchRate = async () => {
    setLoading(true);
    try {
      const newRate = await getExchangeRate();
      setPreviousRate(rate);
      setRate(newRate);
      setLastUpdate(new Date());
    } catch (error) {
      console.error('Error al obtener tipo de cambio:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchRate();
    // Actualizar automáticamente cada hora
    const interval = setInterval(fetchRate, 1000 * 60 * 60);
    return () => clearInterval(interval);
  }, []);

  const getTrend = () => {
    if (!previousRate || !rate) return null;
    if (rate > previousRate) return 'up';
    if (rate < previousRate) return 'down';
    return 'stable';
  };

  const trend = getTrend();

  return (
    <Paper 
      elevation={2} 
      sx={{ 
        p: 2, 
        display: 'flex', 
        alignItems: 'center', 
        gap: 2,
        borderLeft: 4,
        borderColor: 'primary.main'
      }}
    >
      <Box sx={{ flexGrow: 1 }}>
        <Typography variant="caption" color="text.secondary">
          Tipo de Cambio USD → MXN
        </Typography>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          {loading ? (
            <CircularProgress size={20} />
          ) : (
            <>
              <Typography variant="h5" sx={{ fontWeight: 'bold', color: 'primary.main' }}>
                {formatMXN(rate || 0)}
              </Typography>
              {trend === 'up' && (
                <Chip 
                  icon={<TrendingUp />} 
                  label="Subió" 
                  color="error" 
                  size="small" 
                  variant="outlined"
                />
              )}
              {trend === 'down' && (
                <Chip 
                  icon={<TrendingDown />} 
                  label="Bajó" 
                  color="success" 
                  size="small" 
                  variant="outlined"
                />
              )}
            </>
          )}
        </Box>
        {lastUpdate && (
          <Typography variant="caption" color="text.secondary">
            Actualizado: {lastUpdate.toLocaleTimeString('es-MX')}
          </Typography>
        )}
      </Box>
      <Tooltip title="Actualizar tipo de cambio">
        <IconButton onClick={fetchRate} disabled={loading} color="primary">
          <Refresh />
        </IconButton>
      </Tooltip>
    </Paper>
  );
};

export default ExchangeRateWidget;