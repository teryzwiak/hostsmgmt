#!/bin/bash

# Ścieżka do systemowego pliku hosts
HOSTS_FILE="/etc/hosts"

# Funkcja wyświetlająca instrukcję (Centrum Pomocy)
show_help() {
    echo "====================================================="
    echo "   MANEDŻER PLIKU HOSTS - INSTRUKCJA (HELP)          "
    echo "====================================================="
    echo "Użycie: hostsmgmt [komenda] [parametry]"
    echo ""
    echo "DOSTĘPNE KOMENDY:"
    echo "  add [IP] [HOST]    Dodaje nową parę IP i hosta."
    echo "                     Przykład: hostsmgmt add 1.2.3.4 google.pl"
    echo ""
    echo "  remove [HOST]      Usuwa wszystkie wpisy dla danej nazwy hosta."
    echo "                     Przykład: hostsmgmt remove google.pl"
    echo ""
    echo "  edit [HOST] [IP]   Zmienia adres IP dla istniejącego hosta."
    echo "                     Przykład: hostsmgmt edit google.pl 5.6.7.8"
    echo ""
    echo "  list               Wyświetla aktualną zawartość pliku /etc/hosts."
    echo ""
    echo "  help               Wyświetla tę instrukcję."
    echo "====================================================="
}

# Sprawdzenie, czy użytkownik ma uprawnienia administratora
if [ "$EUID" -ne 0 ]; then
  echo "BŁĄD: Ta operacja wymaga uprawnień administratora."
  echo "Uruchom komendę jako: sudo hostsmgmt $1"
  exit 1
fi

case "$1" in
    add)
        IP=$2
        HOSTNAME=$3
        if [ -z "$IP" ] || [ -z "$HOSTNAME" ]; then
            echo "Błąd: Brakujące parametry dla 'add'."
            show_help
        else
            echo "$IP $HOSTNAME" >> $HOSTS_FILE
            echo "Sukces: Dodano $IP dla $HOSTNAME."
        fi
        ;;
    remove)
        HOSTNAME=$2
        if [ -z "$HOSTNAME" ]; then
            echo "Błąd: Musisz podać nazwę hosta do usunięcia."
            show_help
        else
            sed -i '.bak' "/$HOSTNAME/d" $HOSTS_FILE
            echo "Sukces: Usunięto wpisy dla $HOSTNAME. Kopia zapasowa: /etc/hosts.bak"
        fi
        ;;
    edit)
        HOSTNAME=$2
        NEW_IP=$3
        if [ -z "$HOSTNAME" ] || [ -z "$NEW_IP" ]; then
            echo "Błąd: Brakujące parametry dla 'edit'."
            show_help
        else
            # sed szuka linii z hostem i zamienia całą linię na nowy adres IP i ten sam host
            sed -i '.bak' "s/.*$HOSTNAME/$NEW_IP $HOSTNAME/" $HOSTS_FILE
            echo "Sukces: Zmieniono IP hosta $HOSTNAME na $NEW_IP."
        fi
        ;;
    list)
        cat $HOSTS_FILE
        ;;
    help|*)
        show_help
        ;;
esac
