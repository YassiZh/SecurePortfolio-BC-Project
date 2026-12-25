// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SecurePortfolio
/// @notice Stores only metadata (IPFS CID, Keccak-256 hash, versions, permissions).
///         Documents stay AES-256-GCM encrypted off-chain on IPFS. Keys are NEVER stored here.
contract SecurePortfolio {
    struct Portfolio {
        string ipfsCID;
        bytes32 portfolioHash;
        uint256 createdAt;
        uint256 updatedAt;
        uint256 version;
        bool exists;
    }

    struct PortfolioVersion {
        string ipfsCID;
        bytes32 portfolioHash;
        uint256 timestamp;
        uint256 version;
    }

    address public owner; // Blockchain Administrator
    bool public paused;

    mapping(address => Portfolio) private portfolios;
    mapping(address => PortfolioVersion[]) private histories;
    mapping(address => mapping(address => bool)) private authorized;

    event PortfolioCreated(address indexed candidate, string ipfsCID, bytes32 portfolioHash, uint256 version, uint256 timestamp);
    event PortfolioUpdated(address indexed candidate, string ipfsCID, bytes32 portfolioHash, uint256 version, uint256 timestamp);
    event RecruiterAuthorized(address indexed candidate, address indexed recruiter, uint256 timestamp);
    event RecruiterRevoked(address indexed candidate, address indexed recruiter, uint256 timestamp);
    event AccessRequested(address indexed candidate, address indexed recruiter, uint256 timestamp);
    event PortfolioVerified(address indexed candidate, address indexed verifier, bool valid, uint256 timestamp);
    event PausedChanged(bool paused);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not administrator");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "Contract paused");
        _;
    }

    modifier portfolioExists(address _candidate) {
        require(portfolios[_candidate].exists, "Portfolio not found");
        _;
    }

    modifier canAccess(address _candidate) {
        require(msg.sender == _candidate || authorized[_candidate][msg.sender], "Recruiter not authorized");
        _;
    }

    constructor() {
        owner = msg.sender;
        emit OwnershipTransferred(address(0), msg.sender);
    }

    // ---------------- Candidate ----------------

    function createPortfolio(string calldata _ipfsCID, bytes32 _portfolioHash) external whenNotPaused {
        require(!portfolios[msg.sender].exists, "Portfolio already exists");
        require(bytes(_ipfsCID).length > 0, "Empty CID");
        require(_portfolioHash != bytes32(0), "Empty hash");

        portfolios[msg.sender] = Portfolio(_ipfsCID, _portfolioHash, block.timestamp, block.timestamp, 1, true);
        histories[msg.sender].push(PortfolioVersion(_ipfsCID, _portfolioHash, block.timestamp, 1));

        emit PortfolioCreated(msg.sender, _ipfsCID, _portfolioHash, 1, block.timestamp);
    }

    function updatePortfolio(string calldata _ipfsCID, bytes32 _portfolioHash)
        external
        whenNotPaused
        portfolioExists(msg.sender)
    {
        require(bytes(_ipfsCID).length > 0, "Empty CID");
        require(_portfolioHash != bytes32(0), "Empty hash");

        Portfolio storage p = portfolios[msg.sender];
        p.ipfsCID = _ipfsCID;
        p.portfolioHash = _portfolioHash;
        p.updatedAt = block.timestamp;
        p.version += 1;
        histories[msg.sender].push(PortfolioVersion(_ipfsCID, _portfolioHash, block.timestamp, p.version));

        emit PortfolioUpdated(msg.sender, _ipfsCID, _portfolioHash, p.version, block.timestamp);
    }

    function authorizeRecruiter(address _recruiter) external whenNotPaused portfolioExists(msg.sender) {
        require(_recruiter != address(0), "Invalid address");
        require(_recruiter != msg.sender, "Cannot authorize yourself");
        require(!authorized[msg.sender][_recruiter], "Already authorized");

        authorized[msg.sender][_recruiter] = true;
        emit RecruiterAuthorized(msg.sender, _recruiter, block.timestamp);
    }

    function revokeRecruiter(address _recruiter) external portfolioExists(msg.sender) {
        require(authorized[msg.sender][_recruiter], "Recruiter not authorized");

        authorized[msg.sender][_recruiter] = false;
        emit RecruiterRevoked(msg.sender, _recruiter, block.timestamp);
    }

    // ---------------- Recruiter ----------------

    /// @notice A recruiter signals that he wants access (the candidate then calls authorizeRecruiter).
    function requestAccess(address _candidate) external portfolioExists(_candidate) {
        emit AccessRequested(_candidate, msg.sender, block.timestamp);
    }

    function isRecruiterAuthorized(address _candidate, address _recruiter) external view returns (bool) {
        return authorized[_candidate][_recruiter];
    }

    function getPortfolio(address _candidate)
        external
        view
        canAccess(_candidate)
        portfolioExists(_candidate)
        returns (string memory ipfsCID, bytes32 portfolioHash, uint256 createdAt, uint256 updatedAt, uint256 version)
    {
        Portfolio storage p = portfolios[_candidate];
        return (p.ipfsCID, p.portfolioHash, p.createdAt, p.updatedAt, p.version);
    }

    function getPortfolioHistory(address _candidate)
        external
        view
        canAccess(_candidate)
        portfolioExists(_candidate)
        returns (PortfolioVersion[] memory)
    {
        return histories[_candidate];
    }

    /// @notice Free check (no transaction).
    function isPortfolioHashValid(address _candidate, bytes32 _hash) external view returns (bool) {
        require(portfolios[_candidate].exists, "Portfolio not found");
        return portfolios[_candidate].portfolioHash == _hash;
    }

    /// @notice Same check, but logs the result in an event (transaction).
    function verifyPortfolio(address _candidate, bytes32 _hash)
        external
        canAccess(_candidate)
        portfolioExists(_candidate)
        returns (bool)
    {
        bool valid = portfolios[_candidate].portfolioHash == _hash;
        emit PortfolioVerified(_candidate, msg.sender, valid, block.timestamp);
        return valid;
    }

    // ---------------- Administrator ----------------

    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit PausedChanged(_paused);
    }

    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "Invalid address");
        emit OwnershipTransferred(owner, _newOwner);
        owner = _newOwner;
    }
}
