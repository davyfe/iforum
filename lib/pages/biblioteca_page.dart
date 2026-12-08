import 'package:flutter/material.dart';
import '/api/biblioteca_api.dart';
import '/cores.dart';
import '/db/emprestimo_dao.dart';
import '/domain/emprestimo.dart';
import '/domain/livro.dart';
import '/widget/build_livro_card.dart';
import '/widget/build_text.dart';
import 'favoritos_livros_page.dart';

class Biblioteca extends StatefulWidget {
  const Biblioteca({super.key});

  @override
  State<Biblioteca> createState() => _BibliotecaState();
}

class _BibliotecaState extends State<Biblioteca> {
  final _buscaController = TextEditingController();
  final _buscaEmprestimoController = TextEditingController();
  final _tiposBusca = {
    'geral': 'Geral',
    'titulo': 'Título',
    'autor': 'Autor',
    'isbn': 'ISBN',
  };
  String tipoBusca = 'geral';
  bool soEmprestimos = false;
  Future<List<Livro>>? futureBusca;
  late Future<List<Livro>> futurePopulares = BibliotecaApi().listarPopulares();
  late Future<List<Emprestimo>> futureEmprestimos =
  EmprestimoDao().listarAtuais();

  @override
  void dispose() {
    _buscaController.dispose();
    _buscaEmprestimoController.dispose();
    super.dispose();
  }

  Future<List<Livro>> _buscarPorIsbn(String isbn) async {
    final livro = await BibliotecaApi().buscarPorIsbn(isbn);
    return livro != null ? [livro] : [];
  }

  void _pesquisar(String termo) {
    final texto = termo.trim();
    setState(() {
      futureBusca = texto.isEmpty
          ? null
          : tipoBusca == 'isbn'
          ? _buscarPorIsbn(texto)
          : BibliotecaApi().pesquisarLivros(texto, tipo: tipoBusca);
    });
  }

  void _onBuscaChanged(String termo) {
    if (soEmprestimos) {
      setState(() {});
    } else {
      _pesquisar(termo);
    }
  }

  void _abrirFiltro() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: BuildText('Buscar por', bold: true, size: 18),
        children: [
          RadioGroup<String>(
            groupValue: tipoBusca,
            onChanged: (v) {
              setState(() => tipoBusca = v!);
              Navigator.of(context).pop();
              if (_buscaController.text.trim().isNotEmpty) {
                _pesquisar(_buscaController.text);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var chave in _tiposBusca.keys)
                  RadioListTile<String>(
                    value: chave,
                    title: BuildText(_tiposBusca[chave]!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _mudarAba(bool emprestimos) {
    setState(() {
      soEmprestimos = emprestimos;
      if (emprestimos) futureEmprestimos = EmprestimoDao().listarAtuais();
    });
  }

  void _recarregarEmprestimos() {
    setState(() {
      futureEmprestimos = EmprestimoDao().listarAtuais();
    });
  }

  String _formatarData(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  DateTime _parseData(String d) {
    final p = d.split('/');
    return DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
  }

  Future<void> _devolver(Emprestimo e) async {
    await EmprestimoDao().devolver(e.id!, _formatarData(DateTime.now()));
    _recarregarEmprestimos();
  }

  Future<void> _renovar(Emprestimo e) async {
    if (e.renovacoes >= 3) return;
    final novaData = _parseData(e.dataPrevista).add(const Duration(days: 14));
    await EmprestimoDao().renovar(
      e.id!,
      _formatarData(novaData),
      e.renovacoes + 1,
    );
    _recarregarEmprestimos();
  }

  void _abrirDetalheEmprestimo(Emprestimo e) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BuildText(e.tituloLivro, bold: true, size: 18),
            BuildText(e.autorLivro, color: Cores.textoTerciario),
            const SizedBox(height: 10),
            BuildText('Emprestado em ${e.dataEmprestimo}', size: 13),
            BuildText(
              'Devolução até ${e.dataPrevista}',
              size: 13,
              color: Colors.redAccent,
            ),
            BuildText('Renovações: ${e.renovacoes}/3', size: 13),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: e.renovacoes >= 3
                        ? null
                        : () {
                      Navigator.of(sheetContext).pop();
                      _renovar(e);
                    },
                    child: const Text('Renovar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _devolver(e);
                    },
                    child: const Text('Devolver'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbas() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          for (var item in {
            'biblioteca': 'Biblioteca',
            'emprestimos': 'Empréstimos',
          }.entries)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => _mudarAba(item.key == 'emprestimos'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: (item.key == 'emprestimos') == soEmprestimos
                        ? Cores.verde
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: BuildText(
                      item.value,
                      bold: true,
                      color: (item.key == 'emprestimos') == soEmprestimos
                          ? Colors.white
                          : Cores.textoTerciario,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cores.fundo,
      appBar: AppBar(
        backgroundColor: Cores.fundo,
        iconTheme: IconThemeData(color: Cores.verde),
        title: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: _buildBarraPesquisa(),
        ),
        actions: [
          IconButton(
            tooltip: 'Livros favoritos',
            icon: const Icon(Icons.bookmark_border),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const FavoritosLivrosPage(),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildAbas(),
          Expanded(
            // IndexedStack mantém as duas abas vivas: trocar não recarrega nada
            child: IndexedStack(
              index: soEmprestimos ? 1 : 0,
              children: [_buildAbaBiblioteca(), _buildAbaEmprestimos()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbaBiblioteca() {
    return FutureBuilder<List<Livro>>(
      future: futureBusca ?? futurePopulares,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: BuildText('Erro ao buscar livros', color: Colors.red),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildConteudo(
          titulo: futureBusca == null ? 'Populares' : 'Resultados',
          buscarPor: true,
          vazio: 'Nenhum livro encontrado',
          cards: [for (final l in snapshot.data!) BuildLivroCard(livro: l)],
        );
      },
    );
  }

  Widget _buildAbaEmprestimos() {
    return FutureBuilder<List<Emprestimo>>(
      future: futureEmprestimos,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: BuildText('Erro ao carregar empréstimos', color: Colors.red),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final termo = _buscaEmprestimoController.text.trim().toLowerCase();
        final lista = snapshot.data!.where((e) {
          return termo.isEmpty ||
              e.tituloLivro.toLowerCase().contains(termo) ||
              e.autorLivro.toLowerCase().contains(termo);
        }).toList();

        return _buildConteudo(
          titulo: 'Empréstimos',
          buscarPor: false,
          vazio: 'Nenhum empréstimo ativo',
          cards: [
            for (final e in lista)
              BuildLivroCard(
                livro: Livro(
                  titulo: e.tituloLivro,
                  autor: e.autorLivro,
                  isbn: e.isbn,
                  capaUrl: e.capaUrl,
                ),
                favoritavel: false,
                subtitulo: 'Devolver até ${e.dataPrevista}',
                onTap: () => _abrirDetalheEmprestimo(e),
              ),
          ],
        );
      },
    );
  }

  Widget _buildConteudo({
    required String titulo,
    required bool buscarPor,
    required String vazio,
    required List<Widget> cards,
  }) {
    final qtd = cards.length;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const SizedBox(height: 8),
        _buildCabecalho(titulo, qtd, buscarPor),
        const SizedBox(height: 16),
        BuildText(
          '$qtd ${qtd == 1 ? 'item encontrado' : 'itens encontrados'}',
          bold: true,
          size: 16,
        ),
        const SizedBox(height: 12),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(
              child: BuildText(vazio, color: Cores.textoTerciario),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, i) => cards[i],
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCabecalho(String titulo, int qtd, bool buscarPor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BuildText(titulo, bold: true, size: 22),
                if (buscarPor) ...[
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: _abrirFiltro,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BuildText(
                          'Buscar por: ${_tiposBusca[tipoBusca]}',
                          bold: true,
                          color: Cores.verde,
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.sync, size: 18, color: Cores.verde),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              BuildText('Livros', size: 13, color: Cores.textoTerciario),
              BuildText('$qtd', bold: true, size: 22),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarraPesquisa() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
      child: TextField(
        controller: soEmprestimos ? _buscaEmprestimoController : _buscaController,
        onChanged: _onBuscaChanged,
        decoration: InputDecoration(
          hintText: soEmprestimos
              ? 'Pesquisar empréstimos...'
              : tipoBusca == 'geral'
              ? 'Pesquisar livros...'
              : 'Buscar por ${_tiposBusca[tipoBusca]!.toLowerCase()}...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}