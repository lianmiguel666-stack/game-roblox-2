# Testes do Aura Guardians (fora do Studio)

Rode na raiz do repositório. As imitações do Roblox ficam em `tools/base/`.

    (cd tools/base/lr && cargo build --release)
    echo 'RAIZ_SRC = "src"' > /tmp/pre.lua
    B=tools/base
    $B/lr/target/release/lr /tmp/pre.lua $B/boot.lua $B/mock.lua $B/mock_extra.lua $B/smoke_mock.lua \
      tools/mock_ag.lua $B/smoke_srv.lua tools/teste_ag.lua $B/fim.lua

Tem que terminar com `total erros: 0`. O teste usa todos os poderes dos 12 guardiões, compra na loja,
usa código, abre fragmentos, equipa/vende do armazém, renasce e confere as chances do sorteio.

Lint: `cp tools/base/rbx.yml tools/base/selene.toml . && selene src`.

Fotos dos guardiões: `python3 tools/base/cena.py tools/cenas_ag.lua saida.json` e depois
`node tools/base/render.js saida.json fotos 2`.
