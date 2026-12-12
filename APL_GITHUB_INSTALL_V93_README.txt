APL V16.4.93 | GITHUB LOADSTRING - HUONG DAN

DA KIEM TRA: File main goc KHONG BI CHINH SUA; dong goi Base64 de giau chu don gian.
Ban V16.4.93 da duoc ban test OK. File main goc SHA256:
6b72eebd5000c5371921a09addcb48b84df4e41d9299497d09b4ffe4c0a1caf2

CANH BAO VE BAO MAT:
GitHub public RAW tai duoc file va ma Lua chay tren client co the bi trich xuat.
Base64 KHONG phai ma hoa an toan. Day chi la che giau ma voi nguoi xem thong thuong.
Khong ai co the cam ket 100% khong bi lay source cua code tai client.
Muon kho doc hon, obfuscate bang mot cong cu chuyen dung (vi du Luraph)
truoc khi upload; van khong bao ve tuyet doi. Khong bo API token / secret vao loader.
Repo GitHub PRIVATE khong load duoc qua raw URL cong khai neu khong xac thuc.

1) Tao repo GitHub PUBLIC (vi du: APL-RELEASE), branch main.
2) CHI UPLOAD file: APL_V16_4_93_GITHUB_ENCODED_MAIN.lua
   KHONG upload file APL_V16_4_93_..._TEST.lua goc neu muon giau source.
3) Mo APL_V16_4_93_GITHUB_LOADER.lua, sua YOUR_GITHUB_USERNAME thanh username GitHub cua ban.
   Neu repo/branch khac, sua URL tuong ung.
4) Sau do su dung loader nay trong executor cho phep HttpGet + loadstring:

   loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/APL-RELEASE/main/APL_V16_4_93_GITHUB_ENCODED_MAIN.lua"))()

   DONG O TREN LA VI DU VOI USERNAME GIA, KHONG CHAY CHO TOI KHI DOI USERNAME.
   QUAN TRONG: Doi URL thanh URL RAW cua FILE GITHUB_LOADER.lua neu ban cung upload loader.

CACH DE NHAT (CHI 1 FILE MAIN TREN GITHUB):
   loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/APL-RELEASE/main/APL_V16_4_93_GITHUB_ENCODED_MAIN.lua"))()
   => URL tren la encoded MAIN; phai doi YOUR_GITHUB_USERNAME.

NEU MUON GIU LOADER RIENG (2 FILE):
   Upload ca APL_V16_4_93_GITHUB_LOADER.lua cung encoded main.
   Sua YOUR_GITHUB_USERNAME trong loader truoc khi upload.
   Sau do chay:
   loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_GITHUB_USERNAME/APL-RELEASE/main/APL_V16_4_93_GITHUB_LOADER.lua"))()

GIU NGUYEN SPAWN UNIT/GEAR/PET, TRADE AO, GDC FX, PLAYER SPAWN CUA V93.
Khong gui trade that / khong sua inventory server.
