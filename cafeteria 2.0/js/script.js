

const menuToggle = document.getElementById("menuToggle");
const menu = document.getElementById("menu");

menuToggle.addEventListener("click", () => {

    menu.classList.toggle("menu-aberto");

    const aberto = menu.classList.contains("menu-aberto");

    menuToggle.setAttribute("aria-expanded", aberto);
    menuToggle.textContent = aberto ? "✕" : "☰";

});


document.querySelectorAll(".menu a").forEach(link => {

    link.addEventListener("click", () => {
        menu.classList.remove("menu-aberto");
        menuToggle.textContent = "☰";
        menuToggle.setAttribute("aria-expanded", "false");
    });

});


const abrirCarrinho = document.getElementById("abrirCarrinho");
const fecharCarrinho = document.getElementById("fecharCarrinho");

const carrinhoPainel = document.getElementById("carrinhoPainel");
const carrinhoOverlay = document.getElementById("carrinhoOverlay");

const carrinhoItens = document.getElementById("carrinhoItens");
const quantidadeCarrinho = document.getElementById("quantidadeCarrinho");
const valorTotal = document.getElementById("valorTotal");



let carrinho = [];

try {
    carrinho = JSON.parse(localStorage.getItem("coffeeCarrinho")) || [];

    if (!Array.isArray(carrinho)) {
        carrinho = [];
    }

   
    carrinho = carrinho.filter(item =>
        item &&
        Number.isInteger(item.id) &&
        typeof item.nome === "string" &&
        Number.isFinite(item.preco) &&
        Number.isInteger(item.quantidade) &&
        item.preco >= 0 &&
        item.quantidade > 0
    );

} catch (erro) {
    carrinho = [];
}



function abrirPainelCarrinho() {

    carrinhoPainel.classList.add("carrinho-aberto");
    carrinhoOverlay.classList.add("overlay-ativo");

    carrinhoPainel.setAttribute("aria-hidden", "false");

}

function fecharPainelCarrinho() {

    carrinhoPainel.classList.remove("carrinho-aberto");
    carrinhoOverlay.classList.remove("overlay-ativo");

    carrinhoPainel.setAttribute("aria-hidden", "true");

}

abrirCarrinho.addEventListener("click", abrirPainelCarrinho);

fecharCarrinho.addEventListener("click", fecharPainelCarrinho);

carrinhoOverlay.addEventListener("click", fecharPainelCarrinho);



function salvarCarrinho() {

    localStorage.setItem(
        "coffeeCarrinho",
        JSON.stringify(carrinho)
    );

}



document.querySelectorAll(".adicionar-carrinho").forEach(botao => {

    botao.addEventListener("click", () => {

        const produto = botao.closest(".produto-card");

        const id = Number(produto.dataset.id);
        const nome = produto.dataset.nome;
        const preco = Number(produto.dataset.preco);

        const itemExistente = carrinho.find(item => item.id === id);

        if (itemExistente) {

            itemExistente.quantidade++;

        } else {

            carrinho.push({
                id: id,
                nome: nome,
                preco: preco,
                quantidade: 1
            });

        }

        salvarCarrinho();
        atualizarCarrinho();

        abrirPainelCarrinho();

    });

});


function atualizarCarrinho() {

    carrinhoItens.innerHTML = "";

    let total = 0;
    let quantidade = 0;

    if (carrinho.length === 0) {

        carrinhoItens.innerHTML =
            '<p class="carrinho-vazio">Seu carrinho está vazio.</p>';

    }

    carrinho.forEach(item => {

        const subtotal = item.preco * item.quantidade;

        total += subtotal;
        quantidade += item.quantidade;

        const elemento = document.createElement("div");

        elemento.classList.add("item-carrinho");

        const nome = document.createElement("h3");
        nome.textContent = item.nome;

        const preco = document.createElement("p");
        preco.textContent =
            `R$ ${item.preco.toFixed(2).replace(".", ",")}`;

        const controles = document.createElement("div");
        controles.classList.add("controles-quantidade");

        const diminuir = document.createElement("button");
        diminuir.textContent = "-";
        diminuir.setAttribute("aria-label", `Diminuir ${item.nome}`);

        diminuir.addEventListener("click", () => {
            alterarQuantidade(item.id, -1);
        });

        const numero = document.createElement("span");
        numero.textContent = item.quantidade;

        const aumentar = document.createElement("button");
        aumentar.textContent = "+";
        aumentar.setAttribute("aria-label", `Aumentar ${item.nome}`);

        aumentar.addEventListener("click", () => {
            alterarQuantidade(item.id, 1);
        });

        const remover = document.createElement("button");
        remover.textContent = "Remover";
        remover.classList.add("remover-item");

        remover.addEventListener("click", () => {
            removerProduto(item.id);
        });

        controles.append(diminuir, numero, aumentar);

        elemento.append(nome, preco, controles, remover);

        carrinhoItens.appendChild(elemento);

    });

    quantidadeCarrinho.textContent = quantidade;

    valorTotal.textContent =
        `R$ ${total.toFixed(2).replace(".", ",")}`;

    salvarCarrinho();

}



function alterarQuantidade(id, valor) {

    const item = carrinho.find(produto => produto.id === id);

    if (!item) return;

    item.quantidade += valor;

    // Remove o produto se a quantidade chegar a zero
    if (item.quantidade <= 0) {

        removerProduto(id);

        return;

    }

    atualizarCarrinho();

}


function removerProduto(id) {

    carrinho = carrinho.filter(item => item.id !== id);

    atualizarCarrinho();

}


const buscarProduto = document.getElementById("buscarProduto");

buscarProduto.addEventListener("input", filtrarProdutos);



const filtroCategoria = document.getElementById("filtroCategoria");

filtroCategoria.addEventListener("change", filtrarProdutos);


function filtrarProdutos() {

    const pesquisa = buscarProduto.value.toLowerCase();

    const categoriaSelecionada = filtroCategoria.value;

    const produtos = document.querySelectorAll(".produto-card");

    produtos.forEach(produto => {

        const nome = produto.dataset.nome.toLowerCase();

        const categoria = produto.dataset.categoria;

        const correspondeNome = nome.includes(pesquisa);

        const correspondeCategoria =
            categoriaSelecionada === "todos" ||
            categoria === categoriaSelecionada;

      
        if (correspondeNome && correspondeCategoria) {

            produto.style.display = "";

        } else {

            produto.style.display = "none";

        }

    });

}


const finalizarCompra = document.getElementById("finalizarCompra");

finalizarCompra.addEventListener("click", () => {

    if (carrinho.length === 0) {

        alert("Seu carrinho está vazio!");

        return;

    }

    alert(
        "Seu pedido foi organizado com sucesso!\n\n" +
        "A finalização e o pagamento serão disponibilizados " +
        "em uma próxima etapa."
    );

});

atualizarCarrinho();
