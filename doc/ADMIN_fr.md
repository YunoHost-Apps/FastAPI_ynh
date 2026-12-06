Pour personnaliser l'application FastAPI, il faut mettre votre code dans `__DATA_DIR__/FastAPIAppFolder/`

Vous pouvez accéder à ce dossier via SFTP, avec l'utilisateur `__APP__` et le mot de passe défini lors de l'installation. Si vous avez perdu ce mot de passe, vous pouvez en définir un nouveau depuis le panneau de configuration de l'application (section « Compte utilisateur »).

Votre code doit contenir un fichier `__init__.py` et l'objet FastAPI doit s'appeler 'app'

Pour installer vos propres dépendances Python, placez un fichier `requirements.txt` dans `__DATA_DIR__/` (ou indiquez un chemin personnalisé dans le panneau de configuration de l'application, section « Information à propos de votre propre code »). Il est installé lors de la prochaine mise à jour ou lors de l'application de la configuration.

Après avoir téléversé du nouveau code, l'application doit être redémarrée pour que les changements soient pris en compte. Vous pouvez le faire soit avec le bouton « Redémarrer l'application » du panneau de configuration, soit en modifiant le fichier `__DATA_DIR__/.restart` (par exemple en lançant `touch .restart` dans le dossier de données). Dans ce cas, systemd redémarre automatiquement l'application.
