'use strict';
// One transaction per save or import. Only expose rows after a successful commit.
const ArtStore = (() => {
  const items = new Map();
  let db;
  const ready = new Promise((resolve, reject) => {
    const request = indexedDB.open('DrawToLife', 1);
    request.onupgradeneeded = () => request.result.createObjectStore('pictures', {keyPath:'id'});
    request.onerror = () => reject(request.error);
    request.onblocked = () => reject(Error('Close any other copies of Draw to Life.'));
    request.onsuccess = () => {
      db = request.result;
      db.onversionchange = () => db.close();
      const read = db.transaction('pictures').objectStore('pictures').getAll();
      read.onsuccess = () => {
        for (const row of read.result) items.set(row.id, row);
        resolve();
      };
      read.onerror = () => reject(read.error);
    };
  });
  function transact(add, remove) {
    return new Promise((resolve, reject) => {
      const tx = db.transaction('pictures', 'readwrite');
      tx.oncomplete = () => {
        if (remove) items.delete(remove);
        for (const row of add) items.set(row.id, row);
        resolve();
      };
      tx.onabort = () => reject(tx.error);
      const store = tx.objectStore('pictures');
      if (remove) store.delete(remove);
      for (const row of add) store.add(row);
    });
  }
  function id() {
    return Array.from(crypto.getRandomValues(new Uint32Array(4)), v=>v.toString(16).padStart(8,'0')).join('');
  }
  return {ready, id, rows:()=>Array.from(items.values()).sort((a,b)=>b.at-a.at),
    add:async rows=>{await ready; await transact(rows);},
    remove:async id=>{await ready; await transact([],id);}};
})();

function exportArt(kind, content) {
  if (window.StudioFiles) window.StudioFiles.exportFile(kind, content);
  else if (window.chrome?.webview) window.chrome.webview.postMessage(kind+'\n'+content);
  else return false;
  return true;
}
document.addEventListener('click', event => {
  const link = event.target.closest('a[download]');
  if (link?.href.startsWith('data:image/png;base64,') &&
      exportArt('png', link.href.slice(22))) event.preventDefault();
});
