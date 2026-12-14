# Sample data for development: users, reported problems and votes.
# Idempotent: running `bin/rails db:seed` again restores the same data
# without duplicating it. Every account uses the password below.
PASSWORD = "motdepasse-dev".freeze

pseudos = %w[alice bruno chloe david emma farid gaelle hugo ines julien]
users = pseudos.index_with do |pseudo|
  User.find_or_create_by!(email_address: "#{pseudo}@example.com") do |user|
    user.pseudo = pseudo
    user.password = PASSWORD
    user.password_confirmation = PASSWORD
  end
end

# Seeded accounts skip the sign-up, so none would be the first-account
# administrator: alice takes the role when no account holds it yet.
users["alice"].update!(admin: true) unless User.exists?(admin: true)

# author, anonymous, category, days ago, title, description, upvotes, downvotes
PROBLEMS = [
  [ "alice", true, "premises", 21, "Chauffage en panne au bâtiment B",
    "Depuis trois semaines, le chauffage du 2e étage du bâtiment B ne fonctionne plus.\nIl fait 16 °C le matin dans les bureaux.", 8, 0 ],
  [ "bruno", false, "resources", 18, "VPN inutilisable le matin",
    "Entre 9 h et 10 h, le VPN coupe toutes les cinq minutes.\nLe télétravail devient impossible sur ce créneau.", 7, 1 ],
  [ "chloe", true, "workload", 15, "Départs non remplacés au service client",
    "Trois départs en six mois sans aucun remplacement. L'équipe absorbe la charge et les heures supplémentaires s'accumulent.", 6, 1 ],
  [ "david", true, "communication", 13, "Décisions annoncées sans explication",
    "Les réorganisations sont annoncées par un simple courriel, sans réunion ni possibilité de poser des questions.", 5, 2 ],
  [ "emma", false, "organization", 11, "Trop de validations pour une simple commande",
    "Une commande de fournitures de 30 € demande quatre signatures et prend deux semaines.", 5, 0 ],
  [ "farid", true, "health_safety", 9, "Sortie de secours encombrée",
    "La sortie de secours du sous-sol est régulièrement bloquée par des cartons de livraison.", 4, 0 ],
  [ "gaelle", false, "training", 8, "Aucune formation sur le nouveau logiciel",
    "Le nouveau logiciel de gestion a été déployé sans formation. Chacun apprend seul, avec beaucoup d'erreurs.", 3, 1 ],
  [ "hugo", true, "compensation", 6, "Primes d'astreinte payées avec deux mois de retard",
    "Les astreintes de janvier et février n'apparaissent toujours pas sur la fiche de paie.", 3, 2 ],
  [ "ines", false, "premises", 5, "Salles de réunion toujours réservées et vides",
    "Des salles sont réservées toute la semaine sans être utilisées. Impossible d'en trouver une libre.", 2, 0 ],
  [ "julien", true, "resources", 4, "Ordinateurs portables trop lents",
    "Les portables ont six ans : il faut dix minutes pour démarrer et les visioconférences saccadent.", 2, 1 ],
  [ "alice", false, "other", 2, "Machine à café en panne",
    "La machine à café du 3e étage est en panne depuis lundi.", 1, 3 ],
  [ "bruno", true, "communication", 1, "Planning des congés publié trop tard",
    "Le planning des congés d'été n'est toujours pas validé, impossible de réserver quoi que ce soit.", 0, 0 ]
].freeze

problems = PROBLEMS.to_h do |pseudo, anonymous, category, days_ago, title, description, upvotes, downvotes|
  author = users.fetch(pseudo)
  problem = Problem.find_or_initialize_by(user: author, title:)
  problem.update!(anonymous:, category:, description:, created_at: days_ago.days.ago)

  # Voters are the other users, in a fixed order, so the scores never change.
  voters = users.values.excluding(author).rotate(days_ago)
  values = Array.new(upvotes, 1) + Array.new(downvotes, -1)
  problem.votes.where.not(user: voters.first(values.size)).delete_all
  voters.zip(values).each do |voter, value|
    next unless value

    problem.votes.find_or_initialize_by(user: voter).update!(value:)
  end

  [ title, problem ]
end

# Discussion threads, by problem title. Each comment is
# [author, hours after its parent (or after the problem), text, replies].
# Problems missing from this list keep no thread, and show no bubble.
THREADS = {
  # Deep thread (six reply levels); alice, the anonymous author, takes part
  # under her pseudo and must never be marked as the author.
  "Chauffage en panne au bâtiment B" => [
    [ "bruno", 5, "Même chose au 3e étage. On travaille en manteau depuis lundi.", [
      [ "chloe", 2, "Quelqu'un a ouvert un ticket aux services généraux ?", [
        [ "david", 1, "Oui, ticket ouvert il y a dix jours. Toujours « en cours d'analyse ».", [
          [ "alice", 3, "Je les ai relancés hier : la pièce de la chaudière est en commande.", [
            [ "emma", 4, "En commande depuis quand ? On nous a déjà fait le coup l'hiver dernier.", [
              [ "alice", 2, "Ils parlent de trois semaines.\nD'ici là, des radiateurs d'appoint doivent arriver.", [
                [ "farid", 6, "Attention aux radiateurs d'appoint sur les vieilles multiprises, c'est comme ça qu'on a eu le court-circuit en 2023.", [] ]
              ] ]
            ] ]
          ] ]
        ] ],
        [ "gaelle", 4, "Le ticket ne suffit pas : il faut que le CSE soit saisi, c'est une question de conditions de travail.", [] ]
      ] ]
    ] ],
    [ "hugo", 30, "Est-ce qu'on peut au moins télétravailler les jours les plus froids ?", [
      [ "ines", 1, "Mon manager a accepté, demandez au vôtre.", [] ]
    ] ]
  ],
  # Signed problem: bruno's replies carry the « Auteur » badge.
  "VPN inutilisable le matin" => [
    [ "julien", 3, "Pareil côté support : on perd la connexion pendant les appels clients.", [
      [ "bruno", 2, "Merci. Si vous pouvez noter les heures exactes des coupures, je les transmets à la DSI.", [
        [ "julien", 20, "9 h 12, 9 h 17, 9 h 31 et 9 h 46 ce matin.", [] ]
      ] ]
    ] ],
    [ "emma", 26, "Le problème vient peut-être de la mise à jour du client VPN de la semaine dernière.", [
      [ "bruno", 1, "Bonne piste, c'est la date à laquelle ça a commencé pour moi aussi.", [] ]
    ] ]
  ],
  # Root comments without any reply.
  "Départs non remplacés au service client" => [
    [ "alice", 6, "Les recrutements sont gelés dans tout le groupe depuis l'été.", [] ],
    [ "hugo", 30, "Chez nous aussi, et les intérimaires ne restent pas plus de deux semaines.", [] ],
    [ "ines", 52, "Est-ce que quelqu'un sait si le gel est officiel ? Rien n'a été annoncé.", [] ]
  ],
  "Décisions annoncées sans explication" => [
    [ "farid", 8, "Une réunion de questions-réponses après chaque annonce suffirait.", [
      [ "gaelle", 3, "Ou au moins une adresse pour envoyer nos questions.", [] ],
      [ "julien", 12, "Il y en avait une, mais personne n'y répondait.", [] ]
    ] ]
  ],
  # Signed problem with a single comment from its author.
  "Trop de validations pour une simple commande" => [
    [ "emma", 48, "Précision : la règle vaut même pour les achats sous le seuil de 50 € prévu par la procédure.", [] ]
  ],
  "Sortie de secours encombrée" => [
    [ "david", 4, "J'ai pris une photo ce matin, c'est toujours le cas.", [
      [ "chloe", 2, "Il faudrait prévenir le responsable sécurité directement, c'est urgent.", [
        [ "david", 1, "Fait. Il passe cet après-midi.", [] ]
      ] ]
    ] ]
  ],
  # Single comment, no reply.
  "Aucune formation sur le nouveau logiciel" => [
    [ "hugo", 10, "Il existe des tutoriels de l'éditeur, mais uniquement en anglais.", [] ]
  ],
  "Primes d'astreinte payées avec deux mois de retard" => [
    [ "julien", 5, "Même chose pour les heures supplémentaires de décembre.", [
      [ "alice", 7, "La paie dit que les relevés arrivent trop tard des managers.", [] ]
    ] ],
    [ "bruno", 26, "Le retard est-il au moins rattrapé sur la paie suivante ?", [] ]
  ]
}.freeze

seed_thread = lambda do |problem, nodes, parent: nil|
  nodes.flat_map do |pseudo, hours, body, replies|
    comment = problem.comments.find_or_initialize_by(user: users.fetch(pseudo), parent:, body:)
    comment.update!(created_at: (parent || problem).created_at + hours.hours)
    [ comment.id, *seed_thread.call(problem, replies, parent: comment) ]
  end
end

problems.each do |title, problem|
  kept = seed_thread.call(problem, THREADS.fetch(title, []))
  # Back to the seeded thread: one statement, whatever the order of replies.
  problem.comments.where.not(id: kept).delete_all
end

puts "Seeds de développement : #{User.count} utilisateurs, #{Problem.count} problèmes, #{Vote.count} votes, " \
     "#{Comment.count} commentaires dans #{Comment.distinct.count(:problem_id)} fils."
puts "Mot de passe de tous les comptes : #{PASSWORD} (par exemple alice@example.com)."
