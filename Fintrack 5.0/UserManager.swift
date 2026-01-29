import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    let username: String
    let email: String
    let phone: String
    let password: String
}

@MainActor
class UserManager: ObservableObject {
    @Published var users: [User] = []
    @Published var currentUser: User? = nil

    init() {
        loadMockUsers()
    }

    func loadMockUsers() {
        users = [
            User(id: UUID(), username: "achille", email: "achille@example.com", phone: "0788000000", password: "123456"),
            User(id: UUID(), username: "reine", email: "reine@example.com", phone: "0788111222", password: "pass1234")
        ]
    }

    func authenticate(email: String, password: String) -> Bool {
        if let user = users.first(where: { $0.email == email && $0.password == password }) {
            currentUser = user
            return true
        }
        return false
    }

    func findUserByEmail(_ email: String) -> User? {
        users.first { $0.email == email }
    }

    func signUp(user: User) -> Bool {
        guard !users.contains(where: { $0.email == user.email }) else {
            return false
        }
        users.append(user)
        return true
    }

    func logout() {
        currentUser = nil
    }
}
