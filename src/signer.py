import hashlibimport jsonfrom datetime import datetime, timezone

def compute_image_hash(image_path: str) -> str:    """Calcula o resumo criptográfico SHA-256 dos bytes exatos da imagem."""    sha256 = hashlib.sha256()    with open(image_path, "rb") as f:        for chunk in iter(lambda: f.read(65536), b""):            sha256.update(chunk)    return sha256.hexdigest()

def create_manifest(image_path: str, author_id: str = "local-device") -> dict:    """Cria o manifesto de autenticidade no momento da captura."""    image_hash = compute_image_hash(image_path)    manifest = {        "version": "1.0",        "algorithm": "SHA-256 / ECDSA-P256",        "timestamp_utc": datetime.now(timezone.utc).isoformat(),        "author_id": author_id,        "sha256_digest": image_hash,    }    return manifest

def save_manifest(image_path: str, manifest: dict) -> str:    """Guarda o manifesto junto à imagem com extensão .lock.json."""    lock_path = f"{image_path}.lock.json"    with open(lock_path, "w", encoding="utf-8") as f:        json.dump(manifest, f, indent=2, ensure_ascii=False)    return lock_path
