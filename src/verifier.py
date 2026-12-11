import jsonfrom signer import compute_image_hash

def verify_image(image_path: str, lock_path: str) -> tuple[bool, str]:    """Compara o hash atual da imagem com o manifesto original."""    try:        with open(lock_path, "r", encoding="utf-8") as f:            manifest = json.load(f)    except FileNotFoundError:        return False, "Ficheiro de verificação (.lock.json) não encontrado."
    expected_hash = manifest.get("sha256_digest")    current_hash = compute_image_hash(image_path)
    if current_hash == expected_hash:        return True, f"ÍNTEGRA — Assinada em {manifest.get('timestamp_utc')}"    return False, "ADULTERADA — O conteúdo da imagem foi modificado após a assinatura."
