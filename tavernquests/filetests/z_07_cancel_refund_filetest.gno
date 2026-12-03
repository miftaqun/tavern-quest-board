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
	realmAddr := chain.PackageAddress("gno.land/r/nym-tavernquest777/tavernquests")
	testing.SetHeight(1000)
	post(cur, alice, 2000000, 100)
	testing.IssueCoins(realmAddr, chain.NewCoins(chain.NewCoin("ugnot", 2000000)))
	println("alice balance before cancel:", balance(cur, alice))
	as(cur, alice, func() { tavernquests.CancelQuest(cross(cur), 1) })
	println("after cancel:", tavernquests.GetQuest(1))
	println("alice balance after cancel:", balance(cur, alice))
}

// Output:
// alice balance before cancel: 0
// after cancel: #1 [cancelled] Clear the cellar — reward 2000000 ugnot, poster g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5, deadline block 1100
// alice balance after cancel: 2000000
