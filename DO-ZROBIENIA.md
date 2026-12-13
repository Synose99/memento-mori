# Do zrobienia

Lista otwartych prac. Po zrobieniu przenieś wpis do CHANGELOG.md.

## Teraz
- [ ] Ikony przedmiotów, augmentów, statystyk i czarów obronnych w stylu T/155 (prośba do Codexa „Interfejs”). Zlecenia: `docs/zlecenia/ikony-przedmiotow.md`, `docs/zlecenia/interfejs-ikony-augmentow.md`. Do tego czasu używane są pola z atlasów `zasoby/ikony`.
- [ ] Animacje czarów obronnych dla czterech bohaterów (prośba do Codexa „Animator spelli” i „Animator postaci”).
- [ ] Warianty animacji czarów zależne od augmentów (Codex „Animator spelli”, zlecenie: `docs/zlecenia/animator-spelli-augmenty.md`).
- [ ] Ekran wyboru augmentu: podświetlenie czarów zmienianych przez augment (pole `czary`).

## Potem
- [ ] Kooperacja sieciowa: do 4 graczy, każdy steruje swoim bohaterem (ENet na desktopie, WebRTC w przeglądarce).
- [ ] Wersja przeglądarkowa z tego samego projektu.
- [ ] Potwory z aktywną obroną (wymaga animacji obrony potworów).
- [ ] Więcej rodzajów potworów niż obecna czwórka i bossowie w pokojach 5 i 10.
- [ ] Wersja III animacji postaci (żywsze rytuały) po jej ukończeniu w pracowni: `narzedzia/synchronizuj.py`.
- [ ] Zapis wyprawy w trakcie.

## Znane problemy
- Czar obronny używa animacji bloku z pracowni, z kolorem postaci. Właściwe animacje są do zrobienia.
- Ruch aktorów w widoku z oddali liczony jest co drugą klatkę, by utrzymać płynność przy ośmiu postaciach.
