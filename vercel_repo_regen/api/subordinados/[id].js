const db = require('../lib/db');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return res.status(405).json({ error: 'Method Not Allowed' });
  try {
    const id = Number(req.query.id); if (!id) return res.status(400).json({ error: 'ID inválido'});
    
    const { rows } = await db.query(`SELECT * FROM obtener_subordinados($1)`, [id]);
    if (!rows || !rows.length) return res.status(404).json({ message: "Sin resultados" });
    return res.json({ message: "subordinados ok", result: rows });
  } catch (err) {
    console.error("Error en subordinados:", err);
    return res.status(500).json({ error: "Error interno" });
  }
};
