// sqflite web worker for sqflite_ffi_web
// This file is required for sqflite to work on web platform

importScripts('https://cdn.jsdelivr.net/npm/sql.js@1.8.0/dist/sql-wasm.js');

let db;

self.addEventListener('message', async (event) => {
    const { type, data } = event.data;

    try {
        switch (type) {
            case 'init':
                const SQL = await initSqlJs({
                    locateFile: file => `https://cdn.jsdelivr.net/npm/sql.js@1.8.0/dist/${file}`
                });
                db = new SQL.Database();
                self.postMessage({ type: 'init', success: true });
                break;

            case 'exec':
                if (!db) {
                    throw new Error('Database not initialized');
                }
                const result = db.exec(data.sql, data.params);
                self.postMessage({ type: 'exec', result, success: true });
                break;

            case 'run':
                if (!db) {
                    throw new Error('Database not initialized');
                }
                db.run(data.sql, data.params);
                self.postMessage({ type: 'run', success: true });
                break;

            default:
                throw new Error(`Unknown message type: ${type}`);
        }
    } catch (error) {
        self.postMessage({ type, success: false, error: error.message });
    }
});
