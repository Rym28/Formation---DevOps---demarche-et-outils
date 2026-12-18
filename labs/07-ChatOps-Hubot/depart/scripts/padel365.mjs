// Description:
//   Piloter Padel365 depuis la messagerie de l'équipe
//
// Commands:
//   padelbot aide - la liste des commandes
//   padelbot version <recette|production> - la version en service
//   padelbot etat - l'état des deux environnements
//   padelbot deploie <version> en <recette|production> - lance le playbook deployer.yml
//   padelbot journal - les dernières demandes : qui, quoi, quand, résultat
import { execFile } from 'node:child_process'
import { appendFileSync, existsSync, readFileSync } from 'node:fs'
import { promisify } from 'node:util'

const executer = promisify(execFile)
const JOURNAL = 'journal.txt'
let enCours = null // un seul déploiement à la fois

// Qui peut déployer en production ? Tout le monde peut déployer en recette.
// ② Exercice 3 : écrivez ici le prénom de la personne autorisée
const AUTORISES_PRODUCTION = ['???']

// L'adresse d'un environnement vient de l'inventaire Ansible : une seule source de vérité
function adresse (environnement) {
  const lignes = readFileSync('inventaire', 'utf8').split('\n')
  const ligne = lignes.find(l => l.startsWith(`padel365-${environnement} `))
  return ligne ? ligne.split('ansible_host=')[1].trim() : null
}

async function version (environnement) {
  const ip = adresse(environnement)
  if (!ip) return 'absent de l\'inventaire'
  try {
    const reponse = await fetch(`http://${ip}/api/version`, { signal: AbortSignal.timeout(3000) })
    return reponse.ok ? (await reponse.json()).commit : `erreur ${reponse.status}`
  } catch { return 'ne répond pas' }
}

// Chaque demande laisse une trace : c'est la moitié de l'intérêt du ChatOps
function tracer (qui, quoi, resultat) {
  const quand = new Date().toISOString().slice(0, 16).replace('T', ' ')
  appendFileSync(JOURNAL, `${quand} | ${qui} | ${quoi} | ${resultat}\n`)
}

export default robot => {
  robot.respond(/aide$/i, async res => {
    await res.send([
      'version <recette|production> : la version en service',
      'etat : les deux environnements',
      'deploie <version> en <recette|production> : lance le déploiement',
      'journal : les dernières demandes'
    ].join('\n'))
  })

  robot.respond(/version (recette|production)$/i, async res => {
    const environnement = res.match[1].toLowerCase()
    await res.send(`${environnement} : ${await version(environnement)}`)
  })

  // ① Exercice 2 : complétez la commande « etat »
  robot.respond(/etat$/i, async res => {
    await res.send(`recette : ${await version('recette')}`)
    await res.send(`production : ${await version('???')}`)
  })

  // [\w.-]+ n'accepte que lettres, chiffres, point et tiret : rien d'autre n'atteint la commande
  robot.respond(/deploie ([\w.-]+) en (recette|production)$/i, async res => {
    const [, demandee, saisie] = res.match
    const environnement = saisie.toLowerCase()
    const qui = res.message.user.name
    const quoi = `deploie ${demandee} en ${environnement}`

    // ③ Exercice 3 : quel environnement est réservé aux personnes autorisées ?
    if (environnement === '???' && !AUTORISES_PRODUCTION.includes(qui)) {
      tracer(qui, quoi, 'refusé')
      return res.send(`Désolé ${qui}, vous n'êtes pas autorisé à déployer en production.`)
    }

    if (enCours) return res.send(`Un déploiement est déjà en cours : ${enCours}.`)
    enCours = quoi

    await res.send(`C'est parti : ${demandee} en ${environnement}, demandé par ${qui}.`)
    try {
      await executer('ansible-playbook', ['deployer.yml', '-e', `cible=${environnement}`, '-e', `version=${demandee}`])
      tracer(qui, quoi, 'réussi')
      await res.send(`${environnement} tourne maintenant en ${await version(environnement)}.`)
    } catch (erreur) {
      tracer(qui, quoi, 'échec')
      const cause = /\S+: not found/.exec(erreur.stdout || '')
      await res.send(`Échec du déploiement. ${cause ? `Image introuvable (${cause[0]}).` : 'Lancez le playbook à la main pour voir le détail.'}`)
    } finally {
      enCours = null
    }
  })

  robot.respond(/journal$/i, async res => {
    await res.send(existsSync(JOURNAL) ? readFileSync(JOURNAL, 'utf8').trim().split('\n').slice(-5).join('\n') : 'Aucune demande pour le moment.')
  })
}
