const db = require('../lib/db');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return res.status(405).json({ error: 'Method Not Allowed' });
  try {
    
    
    const { rows } = await db.query(`SELECT * FROM public.resumen_totales_informes_reciente()`);
    if (!rows || !rows.length) return res.status(404).json({ message: "Sin resultados" });
    return res.json({ message: "obtenerTotales ok", result: rows });
  } catch (err) {
    console.error("Error en obtenerTotales:", err);
    return res.status(500).json({ error: "Error interno" });
  }
};
