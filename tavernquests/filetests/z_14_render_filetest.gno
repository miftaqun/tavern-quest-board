// PKGPATH: gno.land/r/nym-tavernquest777/main

package main

import (
	"chain"
	"chain/banker"
	"testing"

	"gno.land/r/nym-tavernquest777/tavernquests"
)

var (
	alice = address("g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5") // poster
	bob   = address("g1zzqd6phlfx0a809vhmykg5c6m44ap9756s7cjj") // adventurer
	carol = address("g1f32nmr66mmu8yu3kty2z9y9pvsmwtymx7yz595") // third party
)

func balance(cur realm, a address) int64 {
	b := banker.NewBanker(banker.BankerTypeRealmSend, cur)
	return b.GetCoins(a).AmountOf("ugnot")
}

func post(cur realm, a address, reward int64, duration int64) string {
	testing.SetRealm(testing.NewUserRealm(a))
	testing.SetOriginSend(chain.NewCoins(chain.NewCoin("ugnot", reward)))
	return tavernquests.PostQuest(cross(cur), "Clear the cellar", "The tavern cellar is full of bugs. Squash them.", duration)
}

func as(cur realm, a address, fn func()) {
	testing.SetRealm(testing.NewUserRealm(a))
	fn()
}

func main(cur realm) {
	testing.SetHeight(1000)
	post(cur, alice, 5000000, 100)
	board := tavernquests.Render("")
	println("board has title:", contains(board, "The Tavern Quest Board"))
	println("board has quest:", contains(board, "Clear the cellar"))
	page := tavernquests.Render("quest/1")
	println("page has header:", contains(page, "Quest #1"))
	println("page has reward:", contains(page, "5000000 ugnot"))
	println("unknown page is not-found:", contains(tavernquests.Render("quest/99"), "not found"))
	println("unknown quest is empty:", tavernquests.GetQuest(42) == "")
}

func contains(s, sub string) bool {
	return len(s) >= len(sub) && (s == sub || len(sub) == 0 || indexOf(s, sub) >= 0)
}

func indexOf(s, sub string) int {
	for i := 0; i+len(sub) <= len(s); i++ {
		if s[i:i+len(sub)] == sub {
			return i
		}
	}
	return -1
}

// Output:
// board has title: true
// board has quest: true
// page has header: true
// page has reward: true
// unknown page is not-found: true
// unknown quest is empty: true
