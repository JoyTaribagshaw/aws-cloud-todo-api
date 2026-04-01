const mysql = require('mysql2/promise');

let pool;

const getPool = async () => {
    if (!pool) {
        pool = mysql.createPool({
            host: process.env.DB_HOST,
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME,
            waitForConnections: true,
            connectionLimit: 10,
            queueLimit: 0
        });
    }
    return pool;
};

exports.handler = async (event) => {
    const method = event.httpMethod;
    const path = event.path;
    const resource = event.resource;
    const id = event.pathParameters ? event.pathParameters.id : null;
    const body = event.body ? JSON.parse(event.body) : null;

    console.log('Event Resource:', resource);
    console.log('Event Method:', method);
    console.log('Event Body:', event.body);

    try {
        const db = await getPool();
        console.log('Database pool established');
        // Basic Table Setup (Proactive creation)
        await db.execute(`
      CREATE TABLE IF NOT EXISTS tasks (
        id INT AUTO_INCREMENT PRIMARY KEY,
        title VARCHAR(255) NOT NULL,
        description TEXT,
        status ENUM('pending', 'completed') DEFAULT 'pending',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

        // Routing logic
        if (resource === "/tasks" && method === "GET") {
            const [rows] = await db.execute('SELECT * FROM tasks');
            return response(200, rows);
        }

        if (resource === "/tasks" && method === "POST") {
            const [result] = await db.execute(
                'INSERT INTO tasks (title, description) VALUES (?, ?)',
                [body.title, body.description || '']
            );
            return response(201, { id: result.insertId, ...body });
        }

        if (resource === "/tasks/{id}" && method === "GET") {
            const [rows] = await db.execute('SELECT * FROM tasks WHERE id = ?', [id]);
            if (rows.length === 0) return response(404, { message: 'Task not found' });
            return response(200, rows[0]);
        }

        if (resource === "/tasks/{id}" && method === "PUT") {
            await db.execute(
                'UPDATE tasks SET title = ?, description = ?, status = ? WHERE id = ?',
                [body.title, body.description, body.status, id]
            );
            return response(200, { id, ...body });
        }

        if (resource === "/tasks/{id}" && method === "DELETE") {
            await db.execute('DELETE FROM tasks WHERE id = ?', [id]);
            return response(200, { message: 'Task deleted' });
        }

        return response(405, { message: 'Method Not Allowed' });
    } catch (error) {
        console.error(error);
        return response(500, { message: 'Internal Server Error', error: error.message });
    }
};

const response = (statusCode, body) => ({
    statusCode,
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
});
