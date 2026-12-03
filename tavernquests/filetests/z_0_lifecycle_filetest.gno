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
)

func balance(cur realm, a address) int64 {
	b := banker.NewBanker(banker.BankerTypeRealmSend, cur)
	return b.GetCoins(a).AmountOf("ugnot")
}

func main(cur realm) {
	realmAddr := chain.PackageAddress("gno.land/r/nym-tavernquest777/tavernquests")

	testing.SetHeight(1000)

	// Alice posts a quest with a 5,000,000 ugnot reward attached.
	testing.SetRealm(testing.NewUserRealm(alice))
	testing.SetOriginSend(chain.NewCoins(chain.NewCoin("ugnot", 5000000)))
	id := tavernquests.PostQuest(cross(cur), "Clear the cellar", "The tavern cellar is full of bugs. Squash them.", 100)
	println("posted id:", id)
	println("count:", tavernquests.QuestCount())
	println("quest 1:", tavernquests.GetQuest(1))

	// Bob accepts it.
	testing.SetRealm(testing.NewUserRealm(bob))
	tavernquests.AcceptQuest(cross(cur), 1)
	println("after accept:", tavernquests.GetQuest(1))

	// The escrowed send lands in the realm (modelled with IssueCoins,
	// the standard test idiom for the origin-send envelope).
	testing.IssueCoins(realmAddr, chain.NewCoins(chain.NewCoin("ugnot", 5000000)))
	println("bob balance before complete:", balance(cur, bob))

	// Alice confirms completion; the full reward pays out to Bob.
	testing.SetRealm(testing.NewUserRealm(alice))
	tavernquests.CompleteQuest(cross(cur), 1)
	println("after complete:", tavernquests.GetQuest(1))
	println("bob balance after complete:", balance(cur, bob))
	println("total paid:", tavernquests.TotalPaid())
}

// Output:
// posted id: 1
// count: 1
// quest 1: #1 [open] Clear the cellar — reward 5000000 ugnot, poster g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5, deadline block 1100
// after accept: #1 [taken] Clear the cellar — reward 5000000 ugnot, poster g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5, deadline block 1100
// bob balance before complete: 0
// after complete: #1 [completed] Clear the cellar — reward 5000000 ugnot, poster g1jg8mtutu9khhfwc4nxmuhcpftf0pajdhfvsqf5, deadline block 1100
// bob balance after complete: 5000000
// total paid: 5000000
