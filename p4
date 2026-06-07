// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.23;

interface ISubmission {
    function getApprovedRecords() external view returns (string[] memory);
    function addRecord(string memory _albumName) external;
    function getUserFavorites(address _address) external view returns (string[] memory);
    function resetUserFavorites() external;
}

contract Submission is ISubmission {
    // OPTYMALIZACJA: Lista zatwierdzonych albumów zapisana w Storage
    string[] private approvedRecords;
    
    // Mapowanie ułatwiające błyskawiczne (i tanie) sprawdzanie czy album jest poprawny
    mapping(string => bool) public isAlbumApproved;

    // Mapowanie ulubionych albumów użytkowników
    mapping(address => string[]) public userFavorites;

    /**
     * @notice Konstruktor uruchamia się tylko RAZ podczas wdrażania kontraktu.
     * Tutaj definiujemy całą listę, oszczędzając gas użytkowników w przyszłości.
     */
    constructor() {
        _addApprovedRecord("Thriller");
        _addApprovedRecord("Back in Black");
        _addApprovedRecord("The Bodyguard");
        _addApprovedRecord("The Dark Side of the Moon");
        _addApprovedRecord("Their Greatest Hits (1971-1975)");
        _addApprovedRecord("Hotel California");
        _addApprovedRecord("Come On Over");
        _addApprovedRecord("Rumours");
        _addApprovedRecord("Saturday Night Fever");
    }

    // Prywatna funkcja pomocnicza do wypełniania listy w konstruktorze
    function _addApprovedRecord(string memory _album) private {
        approvedRecords.push(_album);
        isAlbumApproved[_album] = true; // Flaga do szybkiej walidacji
    }

    /**
     * @notice Zwraca pełną listę zatwierdzonych albumów.
     * Zgodne z interfejsem, pobiera dane bezpośrednio z gotowej tablicy.
     */
    function getApprovedRecords() external view override returns (string[] memory) {
        return approvedRecords;
    }

    /**
     * @notice Dodaje album do ulubionych użytkownika.
     * OPTYMALIZACJA: Zamiast pętli for, sprawdzamy mapowanie w ułamku sekundy (O(1)).
     */
    function addRecord(string memory _albumName) external override {
        // Sprawdzenie flagi w mapowaniu - drastyczna oszczędność gasu!
        require(isAlbumApproved[_albumName], "Album nie znajduje sie na liscie zatwierdzonych");

        userFavorites[msg.sender].push(_albumName);
    }

    function getUserFavorites(address _address) external view override returns (string[] memory) {
        return userFavorites[_address];
    }

    function resetUserFavorites() external override {
        delete userFavorites[msg.sender];
    }
}
