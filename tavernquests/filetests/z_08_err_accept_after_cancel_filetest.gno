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
	post(cur, alice, 1000000, 100)
	testing.IssueCoins(chain.PackageAddress("gno.land/r/nym-tavernquest777/tavernquests"), chain.NewCoins(chain.NewCoin("ugnot", 1000000)))
	as(cur, alice, func() { tavernquests.CancelQuest(cross(cur), 1) })
	as(cur, bob, func() { tavernquests.AcceptQuest(cross(cur), 1) })
}

// Error:
// AcceptQuest: quest is not open
