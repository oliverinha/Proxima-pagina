# Próxima Página

Aplicativo Flutter + Dart desenvolvido para a Atividade Final de **Programação Mobile I (IFRO Ariquemes — Opção B: Curadoria Literária)**.

O **Próxima Página** é uma estante de livros para um clube de leitura: permite buscar livros reais na API pública da Open Library, visualizar a ficha da obra, salvar na estante pessoal com justificativa e status (*Para ler* / *Lido*), além de receber notificações Push via Firebase Cloud Messaging.

## Estrutura do projeto

- `lib/main.dart`: inicialização do Firebase, FCM (`PushService`), tema Material 3 e `AuthGate`.
- `lib/firebase_options.dart`: placeholder que deve ser sobrescrito pelo comando `flutterfire configure`.
- `lib/models/`: modelos `LivroBusca`, `LivroDetalhe` e `LivroEstante`.
- `lib/services/`: `OpenLibraryService`, `AuthService`, `EstanteService` e `PushService`.
- `lib/screens/`: `AuthGate`, `LoginScreen`, `CadastroScreen`, `HomeScreen`, `BuscaScreen`, `DetalheLivroScreen`, `EstanteScreen` e `EditarLivroScreen`.
- `lib/widgets/`: `CapaLivro`, `EstadoVazio` e `EstadoErro`.
- `firestore.rules`: regras de segurança do Cloud Firestore isolando a estante por `uid`.

## Passos manuais para configurar e rodar (Seção 8)

1. **Instalar ferramentas**: instale o Flutter SDK, o Android Studio e configure um emulador Android com **Google Play / Google APIs** (ou conecte um celular Android físico).
2. **Criar projeto no Firebase**: acesse o [Console do Firebase](https://console.firebase.google.com/) e crie um novo projeto.
3. **Configurar o FlutterFire na raiz do projeto**:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Selecione o projeto criado e a plataforma **Android** (`br.edu.ifro.proximapagina`). Esse comando irá gerar/atualizar `lib/firebase_options.dart` e `android/app/google-services.json`.
4. **Ativar autenticação por E-mail/Senha**:
   - No Console do Firebase, vá em **Authentication** → **Sign-in method** → ative **E-mail/senha**.
5. **Criar banco e aplicar regras no Firestore**:
   - No Console do Firebase, vá em **Firestore Database** → **Criar banco de dados** (modo produção).
   - Acesse a aba **Regras**, cole o conteúdo do arquivo `firestore.rules` deste repositório e clique em **Publicar**.
6. **Rodar o app e obter o token FCM**:
   ```bash
   flutter run
   ```
   Aceite a permissão de notificações no Android e copie o `FCM TOKEN: ...` impresso no console de debug.
7. **Colocar o app em segundo plano** (minimize o aplicativo no emulador/celular).
8. **Enviar notificação de teste pelo Console**:
   - No Console do Firebase, vá em **Messaging** → **Nova campanha** → **Notificações**.
   - Título: `Próxima Página`
   - Texto: `Próxima Página: escolha um livro para o próximo encontro.`
   - Clique em **Enviar mensagem de teste**, cole o token FCM copiado e clique em **Testar**.
9. **Validar abertura**: toque na notificação recebida e observe o app abrindo diretamente na aba **Minha Estante** com o texto da mensagem exibido em `SnackBar`.
