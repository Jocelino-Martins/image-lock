import sysfrom signer import create_manifest, save_manifestfrom verifier import verify_image

def main():    if len(sys.argv) < 3:        print("Uso:")        print(" Assinar: python src/cli.py sign <caminho_imagem>")        print(" Verificar: python src/cli.py verify <caminho_imagem>")        sys.exit(1)
    command = sys.argv[1].lower()    image_path = sys.argv[2]
    if command == "sign":        manifest = create_manifest(image_path)        lock_file = save_manifest(image_path, manifest)        print(f"Imagem protegida com sucesso: {lock_file}")    elif command == "verify":        is_valid, message = verify_image(image_path, f"{image_path}.lock.json")        print(message)        sys.exit(0 if is_valid else 2)    else:        print(f"Comando desconhecido: {command}")        sys.exit(1)

if __name__ == "__main__":    main()
