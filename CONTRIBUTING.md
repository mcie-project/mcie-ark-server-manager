# Contribuer à MCIE ARK Server Manager

- Signalez un problème dans les [Issues](https://github.com/mcie-project/mcie-ark-server-manager/issues) : version de Debian, carte ou monde, nombre de joueurs, RAM de la machine, et le journal (`sudo journalctl -u ark-server -n 200` ou l'onglet Journaux du panneau).
- Proposez une amélioration par une *pull request* : un sujet par demande, textes en français.
- Vérifications avant d'envoyer : `bash -n mcie-ark-server-manager/install.sh iso/construire-iso.sh`, `python3 -m py_compile mcie-ark-server-manager/panel/app.py`, puis une construction d'ISO (`bash iso/construire-iso.sh`).
- Le panneau doit rester sans dépendance externe (Python 3 standard uniquement).
