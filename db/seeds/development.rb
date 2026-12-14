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

PROBLEMS.each do |pseudo, anonymous, category, days_ago, title, description, upvotes, downvotes|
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
end

puts "Seeds de développement : #{User.count} utilisateurs, #{Problem.count} problèmes, #{Vote.count} votes."
puts "Mot de passe de tous les comptes : #{PASSWORD} (par exemple alice@example.com)."
